# MT5 Copier (HEDGING) — MASTER / HUB / SLAVE (Python + Tkinter + TCP)

Sistema profesional de copiado de operaciones para MetaTrader 5 (cuentas HEDGING), con arquitectura:
- MASTER (detecta eventos por snapshots en MT5)
- HUB (servidor TCP que rebroadcast)
- SLAVE (ejecuta órdenes y mantiene mapping master_ticket -> slave_ticket)

## Requisitos
- Windows 10/11
- MetaTrader 5 instalado y logueado
- Python 3.11 (recomendado)
- El terminal MT5 debe estar abierto para que la API funcione

## Instalación (modo dev)
```bat
cd mt5_copier
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

## Ejecutar
1) Iniciar HUB:
```bat
python -m apps.hub_server_tk
```

2) Iniciar MASTER:
```bat
python -m apps.app_master_tk
```

3) Iniciar SLAVE:
```bat
python -m apps.app_slave_tk
```

## Copy local vs remoto
- Local/LAN: HUB en tu PC o red local (IP privada).
- Remoto: HUB en VPS con el puerto expuesto (firewall abierto). MASTER y SLAVE se conectan a la IP pública del VPS.

## Licencia (Nivel 1)
Este proyecto puede incluir validación por archivo firmado (offline).

Requisitos:
- Colocar `license.key` en la carpeta `mt5_copier` (junto a los `RUN_*.bat`).
- El secreto de firma debe estar definido en la variable de entorno `MT5_COPIER_LICENSE_SECRET` y debe coincidir con el usado para generar la licencia.

Generación (ejemplo):
```bat
cd mt5_copier
setx MT5_COPIER_LICENSE_SECRET "TU_SECRETO_LARGO_AQUI"
py tools\gen_license.py --license-id LIC-001 --client "Cliente X" --max-slaves 5 --allow-remote true --out license.key
```

## Notas importantes
- Diseñado para cuentas HEDGING: se trabaja por ticket (posición).
- La detección de BE en MASTER es una regla simple: `SL == price_open` (tolerancia mínima).
- SLAVE persiste mapping en `data/mapping.json`.

## Build EXE (PyInstaller)
1) Instalar PyInstaller:
```bat
pip install pyinstaller
```

2) Ejecutar:
```bat
build_exe.bat
```

Genera ejecutables en `dist/`.

## Instalador (Inno Setup)
- Instalar Inno Setup en Windows
- Abrir `installer.iss` y compilar
- El instalador toma los EXE desde `dist\`

## Seguridad (estructura preparada)
Actualmente TCP es plano (sin TLS/HMAC). La arquitectura ya separa transporte y payload para agregar:
- API KEY
- firma HMAC
- TLS/SSL

## Troubleshooting
- `MetaTrader5 package not available`: instalar dependencias y ejecutar en Windows.
- `MT5 initialize FAILED`: abrir MT5, verificar login, habilitar permisos.
- Si los símbolos tienen sufijo (ej. XAUUSDm), configuralo en SLAVE.


## Single-EXE mode (Launcher)

This project can be distributed as **one EXE** (`mt5_copier.exe`) that can run any module:

- `mt5_copier.exe` → shows a selector (HUB / MASTER / SLAVE)
- `mt5_copier.exe --role hub` → runs HUB directly
- `mt5_copier.exe --role master` → runs MASTER directly
- `mt5_copier.exe --role slave` → runs SLAVE directly

### Run from source (recommended on dev)
Use `py` (Windows Python Launcher):

```bat
py -m apps.hub_server_tk
py -m apps.app_master_tk
py -m apps.app_slave_tk
```

Or run the launcher:

```bat
py -m apps.launcher_tk
```

### Build one EXE
```bat
py -m pip install pyinstaller
build_exe.bat
```

Output: `dist\mt5_copier.exe`

### Inno Setup installer (single EXE)
The installer uses **components** (HUB / MASTER / SLAVE). Depending on what you select, it will create the corresponding shortcuts that pass `--role ...` to the same EXE.

## Remote HUB (VPS / ngrok)
- Set HUB bind host to `0.0.0.0` on the VPS.
- Open the HUB TCP port on the VPS firewall/security group.
- To use ngrok TCP, run ngrok on the VPS (or same host as HUB) and use the provided `domain:port` in MASTER/SLAVE (e.g., `0.tcp.ngrok.io:12345`).
