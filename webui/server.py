#!/usr/bin/env python3
"""
Simple HTTP server for CLARA Compiler Demo WebUI
Provides backend API for file operations and compilation
"""

import os
import json
import subprocess
import tempfile
from http.server import HTTPServer, SimpleHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
import struct

class ClaraServerHandler(SimpleHTTPRequestHandler):
    """HTTP handler for CLARA compiler demo"""

    def do_GET(self):
        """Handle GET requests"""
        parsed = urlparse(self.path)

        # Serve static HTML
        if parsed.path == '/' or parsed.path == '/compiler_demo.html':
            self.path = '/compiler_demo.html'
            return SimpleHTTPRequestHandler.do_GET(self)

        # Extract hash from WASM (must be before .wasm check!)
        if parsed.path.startswith('/extract-hash/'):
            filename = parsed.path.split('/')[-1]
            self.extract_wasm_hash(filename)
            return

        # Get WASM info (must be before .wasm check!)
        if parsed.path.startswith('/wasm-info/'):
            filename = parsed.path.split('/')[-1]
            self.get_wasm_info(filename)
            return

        # Serve WASM files from /tmp
        if parsed.path.endswith('.wasm'):
            filename = parsed.path.split('/')[-1]
            self.serve_wasm_file(filename)
            return

        return SimpleHTTPRequestHandler.do_GET(self)

    def do_POST(self):
        """Handle POST requests"""
        content_length = int(self.headers['Content-Length'])
        post_data = self.rfile.read(content_length)
        data = json.loads(post_data.decode('utf-8'))

        parsed = urlparse(self.path)

        # Save file
        if parsed.path == '/save':
            self.save_file(data['filename'], data['content'])
            return

        # Execute command
        if parsed.path == '/execute':
            self.execute_command(data['command'])
            return

        self.send_error(404)

    def serve_wasm_file(self, filename):
        """Serve WASM file from /tmp"""
        try:
            filepath = os.path.join('/tmp', filename)

            if not os.path.exists(filepath):
                self.send_error(404, 'WASM file not found')
                return

            with open(filepath, 'rb') as f:
                wasm_data = f.read()

            self.send_response(200)
            self.send_header('Content-Type', 'application/wasm')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            self.wfile.write(wasm_data)

        except Exception as e:
            self.send_error(500, str(e))

    def save_file(self, filename, content):
        """Save file to temporary directory"""
        try:
            filepath = os.path.join('/tmp', filename)
            with open(filepath, 'w') as f:
                f.write(content)

            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            self.wfile.write(json.dumps({'success': True, 'path': filepath}).encode())
        except Exception as e:
            self.send_error(500, str(e))

    def execute_command(self, command):
        """Execute CLARA compiler command"""
        try:
            # Change to /tmp for execution
            result = subprocess.run(
                command,
                shell=True,
                cwd='/tmp',
                capture_output=True,
                text=True,
                timeout=10
            )

            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()

            response = {
                'stdout': result.stdout,
                'stderr': result.stderr,
                'returncode': result.returncode
            }
            self.wfile.write(json.dumps(response).encode())

        except subprocess.TimeoutExpired:
            self.send_error(500, 'Command timeout')
        except Exception as e:
            self.send_error(500, str(e))

    def extract_wasm_hash(self, filename):
        """Extract audit hash from WASM custom section"""
        try:
            filepath = os.path.join('/tmp', filename)

            if not os.path.exists(filepath):
                self.send_error(404, 'WASM file not found')
                return

            # Parse WASM binary to find custom section
            with open(filepath, 'rb') as f:
                wasm_data = f.read()

            hash_value = self.parse_wasm_custom_section(wasm_data, 'clara_audit')

            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()

            response = {'hash': hash_value}
            self.wfile.write(json.dumps(response).encode())

        except Exception as e:
            self.send_error(500, str(e))

    def parse_wasm_custom_section(self, wasm_data, section_name):
        """Parse WASM binary to extract custom section data"""
        # WASM magic number and version
        if wasm_data[:4] != b'\x00asm':
            return None

        offset = 8  # Skip magic + version

        while offset < len(wasm_data):
            # Read section ID
            section_id = wasm_data[offset]
            offset += 1

            # Read section size (LEB128)
            section_size, bytes_read = self.read_leb128(wasm_data, offset)
            offset += bytes_read

            # Custom section (ID = 0)
            if section_id == 0:
                section_data = wasm_data[offset:offset + section_size]

                # Read name length
                name_len, bytes_read = self.read_leb128(section_data, 0)
                name_start = bytes_read
                name = section_data[name_start:name_start + name_len].decode('utf-8')

                if name == section_name:
                    # Extract data after name
                    data_start = name_start + name_len
                    hash_data = section_data[data_start:]
                    return hash_data.decode('utf-8')

            offset += section_size

        return None

    def read_leb128(self, data, offset):
        """Read LEB128 encoded unsigned integer"""
        result = 0
        shift = 0
        bytes_read = 0

        while True:
            byte = data[offset + bytes_read]
            bytes_read += 1

            result |= (byte & 0x7F) << shift
            shift += 7

            if (byte & 0x80) == 0:
                break

        return result, bytes_read

    def get_wasm_info(self, filename):
        """Get WASM file information"""
        try:
            filepath = os.path.join('/tmp', filename)

            if not os.path.exists(filepath):
                self.send_error(404, 'WASM file not found')
                return

            file_size = os.path.getsize(filepath)

            # Count custom sections
            with open(filepath, 'rb') as f:
                wasm_data = f.read()

            custom_sections = []
            offset = 8  # Skip magic + version

            while offset < len(wasm_data):
                section_id = wasm_data[offset]
                offset += 1

                section_size, bytes_read = self.read_leb128(wasm_data, offset)
                offset += bytes_read

                if section_id == 0:  # Custom section
                    section_data = wasm_data[offset:offset + section_size]
                    name_len, name_bytes = self.read_leb128(section_data, 0)
                    name = section_data[name_bytes:name_bytes + name_len].decode('utf-8')
                    custom_sections.append(name)

                offset += section_size

            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()

            response = {
                'size': file_size,
                'customSections': ', '.join(custom_sections) if custom_sections else 'None'
            }
            self.wfile.write(json.dumps(response).encode())

        except Exception as e:
            self.send_error(500, str(e))


def run_server(port=8080):
    """Start HTTP server"""
    # Change to webui directory
    os.chdir('/home/petitan/teszt3/clara-rust/webui')

    server_address = ('', port)
    httpd = HTTPServer(server_address, ClaraServerHandler)

    print(f'╔═══════════════════════════════════════════════════════════╗')
    print(f'║       CLARA Compiler Demo Server                         ║')
    print(f'╚═══════════════════════════════════════════════════════════╝')
    print()
    print(f'🌐 Server running at: http://localhost:{port}')
    print(f'📂 Serving from: /home/petitan/teszt3/clara-rust/webui')
    print(f'📝 Open: http://localhost:{port}/compiler_demo.html')
    print()
    print(f'Press Ctrl+C to stop server')
    print()

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print('\n\n✅ Server stopped')
        httpd.server_close()


if __name__ == '__main__':
    run_server()
