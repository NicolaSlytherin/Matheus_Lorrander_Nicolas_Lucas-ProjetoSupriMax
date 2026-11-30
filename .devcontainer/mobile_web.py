"""Abre o app mobile (Flet) como pagina web na porta 8550, dentro do Codespace."""
import os
import sys

# Permite os imports "from mobile.screens..." usados pelo app.
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "SupriMax-Unificado"))

import flet as ft
from mobile.app import main

ft.run(main, view=ft.AppView.WEB_BROWSER, port=8550)
