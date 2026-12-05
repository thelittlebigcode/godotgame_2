#!/usr/bin/env python3
"""Servidor HTTP local ligero para probar la exportación Web (HTML5) de Godot en localhost."""

import http.server
import mimetypes
import os
import socketserver
import webbrowser

PORT = 8080
WEB_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "build", "web")

# Asegurar MIME types correctos para Godot 4 WebAssembly
mimetypes.add_type("application/wasm", ".wasm")
mimetypes.add_type("application/javascript", ".js")
mimetypes.add_type("application/octet-stream", ".pck")


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=WEB_DIR, **kwargs)

    def end_headers(self):
        # Evitar caché agresivo durante pruebas de desarrollo
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        super().end_headers()


if __name__ == "__main__":
    os.makedirs(WEB_DIR, exist_ok=True)
    index_path = os.path.join(WEB_DIR, "index.html")
    if not os.path.exists(index_path):
        print(f"[AVISO] Aún no existe {index_path}.")
        print("Exporta primero desde Godot: Proyecto -> Exportar -> Web -> Exportar Proyecto.")

    with socketserver.TCPServer(("127.0.0.1", PORT), Handler) as httpd:
        url = f"http://localhost:{PORT}"
        print(f"Servidor Web activo en {url}")
        print(f"Sirviendo carpeta: {WEB_DIR}")
        print("Presiona Ctrl+C para detener.")
        if os.path.exists(index_path):
            webbrowser.open(url)
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nServidor detenido.")
