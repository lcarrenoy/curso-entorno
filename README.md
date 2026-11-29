# Clase 0: prepara tu computadora (por ruta profesional)

Antes de la primera clase cada alumno deja su PC lista **solo con lo de su ruta**. Instalar todo de golpe tarda horas y ocupa decenas de GB.

Funciona en Windows 10/11, en cualquier usuario y en cualquier carpeta. Los scripts no tienen rutas fijas:
- `%USERPROFILE%` (`$env:USERPROFILE`) es la carpeta de quien lo ejecuta.
- `%~dp0` y `$PSScriptRoot` son la carpeta donde descomprimiste el curso.

Necesita **winget**. Viene con Windows 11; en Windows 10 se instala "App Installer" desde Microsoft Store.

## Empieza aquí: un solo comando

Abre **PowerShell** (tecla Windows → escribe *PowerShell* → Enter), pega esta línea y presiona Enter:

```powershell
irm https://raw.githubusercontent.com/lcarrenoy/curso-entorno/main/EMPEZAR.ps1 | iex
```

Descarga la última versión del curso en tu carpeta `Documentos\curso-entorno` (también si tus Documentos están en OneDrive) y abre un menú.

### Paso a paso la primera vez

1. **Elige `1` (Revisar mi PC).** No instala nada; es seguro.
2. **Elige tus áreas** con números separados por coma, por ejemplo `2,5` (analítica + IA), o `T` para todas. La base siempre se incluye.
3. **Espera 1 o 2 minutos**: el script consulta la última versión de cada herramienta.
4. **Lee el resultado:**
   - `[OK]` verde: lo tienes y está al día.
   - `[VIEJA]` amarillo: lo tienes, pero hay una versión más nueva.
   - `[FALTA]` rojo: no lo tienes.
   - `[PATH]` amarillo: está instalado, pero la terminal no lo encuentra. Cierra y abre PowerShell.
   - `[WEB]` gris: es una cuenta que debes crear tú en esa página (gratis o de prueba).
   - Arriba aparecen los **chequeos de la PC**, por ejemplo la virtualización, Git y la llave SSH. Cada uno dice qué hacer si falla.
5. Vuelves al menú. Con `0` sales.

### Qué hace cada opción del menú

| Opción | Qué hace | ¿Cambia tu PC? |
|---|---|---|
| `1` Revisar mi PC | Muestra qué tienes, qué versión y qué falta | No |
| `2` Instalar lo de mi ruta | Instala solo lo que **falta** de las áreas que elijas | Sí |
| `3` Actualizar | Sube a la última versión todo lo de tus áreas, incluido lo que ya tenías (por ejemplo Docker) | Sí |
| `4` Desinstalar | Quita **solo lo que instaló el curso**. Lo que ya tenías antes no se toca | Sí |
| `5` Abrir carpeta | Abre `Documentos\curso-entorno` | No |

Para volver al menú otro día, pega la misma línea: siempre descarga la versión más nueva del curso.

### Si algo sale mal

- Si Windows pide permiso de administrador al instalar un programa, acepta. Es el instalador de ese programa.
- Si aparece un error en rojo, toma una **captura de toda la ventana** y envíasela al profesor.
- **Nunca copies el contenido de los archivos `.ps1` en la terminal.** Si lo haces, el script no encuentra su carpeta y falla. Usa siempre la línea de arriba o los `.cmd`.

## Descarga manual (alternativa)

**[⬇ Descargar curso-entorno.zip](https://github.com/lcarrenoy/curso-entorno/releases/latest/download/curso-entorno.zip)** (siempre la última versión)

O desde PowerShell, sin navegador:

```powershell
Invoke-WebRequest https://github.com/lcarrenoy/curso-entorno/releases/latest/download/curso-entorno.zip -OutFile "$env:USERPROFILE\Downloads\curso-entorno.zip"; Expand-Archive "$env:USERPROFILE\Downloads\curso-entorno.zip" "$env:USERPROFILE\Documents" -Force; explorer "$env:USERPROFILE\Documents\curso-entorno"
```

## Cómo se usa (doble clic)

1. Descarga el zip y descomprímelo, por ejemplo en `Documentos\curso-entorno`.
2. **`VERIFICAR.cmd`** revisa tu PC y no instala nada. Te dice:
   - qué tienes instalado;
   - qué versión tienes y cuál es la última;
   - qué falta para tu ruta.
3. **`INSTALAR.cmd`** te muestra un menú. Eliges tus áreas con números (ej. `1,2,5`) y se instala solo lo que falta. La **base** siempre se incluye.
4. **`DESINSTALAR.cmd`** quita lo que instaló el curso, para volver a probar desde cero.

Si Windows muestra "Windows protegió su PC", haz clic en *Más información → Ejecutar de todas formas*. Pasa porque el archivo viene de internet.

## Las áreas

Siguen las 6 áreas de los 300 roles del Career GPS de Planet STEAM.

| # | `-Area` | Roles | Qué trae |
|---|---|---|---|
| 1 | `base` | Todas | Git, GitHub CLI, VS Code, PowerShell 7, Windows Terminal, uv, Python 3.13, Node.js LTS, Quarto, Claude Code, gitleaks, Bitwarden |
| 2 | `analitica` | Data Analyst, BI | Power BI Desktop, R, RStudio, DBeaver, pandas, plotly, duckdb, polars, Streamlit, JupyterLab |
| 3 | `ciencia-datos` | Data Scientist, ML Engineer | scikit-learn, XGBoost, LightGBM, Prophet, SHAP, Optuna, MLflow, Evidently, OR-Tools, PyTorch (CPU) |
| 4 | `ingenieria-datos` | Data / Analytics Engineer | Java 17, Docker, WSL 2, DuckDB CLI, Databricks CLI, Astro CLI (Airflow), PySpark, Delta, dbt, Great Expectations, Kafka |
| 5 | `ia` | AI / LLM Engineer, Agentes, RAG | Ollama, Codex CLI, Gemini CLI, SDK de Anthropic/OpenAI/Gemini, LangChain, LangGraph, LlamaIndex, MCP, FastAPI, transformers, ChromaDB, FAISS, Ragas, DeepEval, Langfuse |
| 6 | `devops-cloud` | DevOps, Cloud, Platform, SRE | Docker, Terraform, kubectl, Helm, minikube, AWS CLI, Azure CLI, Google Cloud CLI |
| 7 | `ciberseguridad` | SOC, Security / AppSec, Pentester, GRC | Wireshark, Burp Suite Community, OWASP ZAP, Trivy, bandit, pip-audit, scapy (Nmap a mano) |
| 8 | `web-apps` | Frontend, Full Stack | pnpm, Vercel CLI, Stripe CLI, extensiones ESLint/Prettier/Tailwind/Astro, Supabase CLI |
| 9 | `programacion` | Backend Go/Rust/Java/.NET, QA | Go, Rust, Java 21, .NET 10, k6, Bruno |
| 10 | `movil` | Mobile | EAS CLI (Expo), ADB; opcionales: Android Studio y Flutter |
| 11 | `automatizacion` | Python Automation, integraciones | requests, Playwright, BeautifulSoup, gspread, Slack, HubSpot, clasp |
| 12 | `producto` | Product Manager, UX, Solutions Engineer | Figma y cuentas de Jira/Confluence, Miro, Trailhead |

Lo pesado o no imprescindible solo se instala con `-IncluirOpcionales`. Por ejemplo: LM Studio, TensorFlow, Android Studio, Visual Studio, SDK de SageMaker/Azure ML/Vertex.

La lista completa está en [catalogo-herramientas.psd1](catalogo-herramientas.psd1). Para agregar o quitar una herramienta, se edita ese archivo y los scripts no se tocan.

## Chequeos de la PC

Antes de la lista de herramientas, los scripts revisan:

| Chequeo | Por qué importa |
|---|---|
| Virtualización activa | Sin ella no arrancan Docker, WSL 2, minikube ni el emulador Android. Se activa en la BIOS (Intel VT-x / AMD SVM). |
| Espacio libre en C: | Docker e IA ocupan mucho |
| winget | Es el que instala los programas |
| Git: nombre y correo | Sin ellos no puedes hacer commit |
| Sesión de GitHub CLI | Para clonar, abrir PRs y subir proyectos |
| Llave SSH | Para conectarte a GitHub sin contraseña |
| Claves de API en variables de Windows | Deben ir en el `.env` de cada proyecto, nunca en Windows |

Si una herramienta aparece como **[PATH]**, está instalada pero la terminal no la encuentra. Cierra y abre la terminal; si sigue, corre el instalador con `-Actualizar`.

## Desde PowerShell (opciones)

```powershell
.\1-Verificar-Entorno.ps1 -Area ia,web-apps            # sin menú
.\1-Verificar-Entorno.ps1 -Area todo -Csv              # reporte CSV en .\reportes\ para el profesor
.\2-Instalar-Entorno.ps1 -Area ingenieria-datos -WhatIf   # muestra qué haría, sin instalar
.\2-Instalar-Entorno.ps1 -Area ia -Actualizar          # sube todo a la última versión
.\2-Instalar-Entorno.ps1 -Area ia -IncluirOpcionales   # agrega lo pesado
.\3-Desinstalar-Entorno.ps1 -WhatIf                    # qué quitaría, sin quitar
.\3-Desinstalar-Entorno.ps1 -Area automatizacion       # quita solo esa área
```

Si PowerShell dice que la ejecución de scripts está deshabilitada, usa los `.cmd` o escribe `powershell -ExecutionPolicy Bypass -File .\<script>.ps1`.

## Cómo instala y cómo desinstala

- **Programas de Windows:** con `winget`, siempre la última versión.
- **Librerías Python:** un entorno virtual **por área** en `%USERPROFILE%\.planetsteam\venvs\<area>`, creado con `uv`. Cada área queda también como kernel de Jupyter.
- **Node y VS Code:** las herramientas de Node con `npm install -g` y las extensiones con `code --install-extension`.
- **Cuentas web:** el script solo te da la lista. Usa siempre planes gratuitos o sandbox y **nunca** pongas una tarjeta real.
- **Registro:** todo lo que instala el curso queda anotado en `%USERPROFILE%\.planetsteam\instalado-por-el-curso.json`.
- **Desinstalar:** `3-Desinstalar-Entorno.ps1` quita **solo lo anotado**, más los entornos Python del curso. Lo que ya tenías antes no se toca.
- **`-Forzar`:** quita también programas que ya estaban. Es solo para PCs o máquinas virtuales de prueba.
- **Logs:** cada instalación y desinstalación deja un log en `%USERPROFILE%\.planetsteam\logs\`.

## Problemas comunes

| Síntoma | Solución |
|---|---|
| Instalé algo y la terminal dice que no existe | Cierra y abre la terminal (el PATH se actualiza al abrirla) |
| Docker no arranca / "Virtualization support not detected" | Activa la virtualización en la BIOS y reinicia; luego `wsl --install` como administrador |
| Airflow en Windows | No corre nativo: se usa con Docker vía `astro dev init` / `astro dev start` |
| Spark falla al escribir archivos en Windows | Practica en WSL o en Databricks Free Edition |
| Sin virtualización y necesitas datos | Databricks Free Edition, BigQuery Sandbox o n8n Cloud |
