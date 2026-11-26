# Catalogo de herramientas por area - Planet STEAM, Clase 0 (entorno)
# Solo ASCII a proposito: Windows PowerShell 5.1 lee mal los acentos sin BOM.
#
# Tipos:
#   winget  -> programa de Windows. Id = id exacto de winget. Cmd/VersionArgs = como leer la version.
#   pip     -> libreria Python, se instala en el entorno virtual del area (uv). Id = nombre en PyPI.
#              Spec (opcional) = lo que se instala si difiere de Id (ej. extras).
#   npm     -> herramienta de Node instalada global. Id = paquete npm.
#   vscode  -> extension de VS Code. Id = publicador.extension
#   web     -> cuenta o servicio web: no se instala, se crea la cuenta. Url = donde.
#   special -> caso especial (WSL). Se verifica con Cmd y se instala con instrucciones.
# Optional = $true -> solo se instala con -IncluirOpcionales (pesado o no imprescindible).
# Los Id de winget se validaron con 'winget show --id <Id> -e' el 2026-11-25.

@{
    PythonVersion = '3.13'

    Areas = @(
        # Alineado con las 6 areas del Excel "300 roles con stack recomendado EE. UU." (2026-11-25):
        # Programacion, Datos y analitica, IA y ML, Cloud y DevOps, Ciberseguridad, Producto y enterprise.
        @{ Key = 'base';             Nombre = 'Base comun';                Roles = 'Todas las rutas (obligatoria)' }
        @{ Key = 'analitica';        Nombre = 'Analitica de datos y BI';   Roles = 'Datos y analitica: Data Analyst, BI / Power BI / Tableau / Looker, Estadistica' }
        @{ Key = 'ciencia-datos';    Nombre = 'Ciencia de datos y ML';     Roles = 'IA y ML: Data Scientist, ML Engineer, MLOps, Applied Scientist' }
        @{ Key = 'ingenieria-datos'; Nombre = 'Ingenieria de datos';       Roles = 'Datos y analitica: Data / Analytics Engineer, Spark, Kafka, dbt, DBA' }
        @{ Key = 'ia';               Nombre = 'Ingenieria de IA';          Roles = 'IA y ML: AI / LLM Engineer, Agentes, RAG, LLMOps' }
        @{ Key = 'devops-cloud';     Nombre = 'DevOps, Cloud y Plataforma'; Roles = 'Cloud y DevOps: DevOps, Cloud AWS/Azure/GCP, Platform, SRE' }
        @{ Key = 'ciberseguridad';   Nombre = 'Ciberseguridad';            Roles = 'Ciberseguridad: SOC Analyst, Security / AppSec Engineer, Pentester, GRC' }
        @{ Key = 'web-apps';         Nombre = 'Desarrollo web y apps';     Roles = 'Programacion: Frontend, Full Stack (Next.js/Supabase/Vercel), APIs' }
        @{ Key = 'programacion';     Nombre = 'Lenguajes y backend';       Roles = 'Programacion: Backend Go/Rust/Java/.NET/PHP/Ruby, QA y pruebas de carga' }
        @{ Key = 'movil';            Nombre = 'Apps moviles';              Roles = 'Programacion: Mobile (Expo/React Native, Flutter, Android)' }
        @{ Key = 'automatizacion';   Nombre = 'Automatizacion e integraciones'; Roles = 'Python Automation, n8n/Make/Power Automate, Apps Script' }
        @{ Key = 'producto';         Nombre = 'Producto y enterprise';     Roles = 'Producto y enterprise: Product Manager, UX, Solutions / Sales Engineer, SAP, Salesforce' }
    )

    Tools = @(
        # ---------------- BASE ----------------
        @{ Area = 'base'; Name = 'Git';                Type = 'winget'; Id = 'Git.Git';                     Cmd = 'git';    VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'GitHub CLI';         Type = 'winget'; Id = 'GitHub.cli';                  Cmd = 'gh';     VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'Visual Studio Code'; Type = 'winget'; Id = 'Microsoft.VisualStudioCode';  Cmd = 'code';   VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'PowerShell 7';       Type = 'winget'; Id = 'Microsoft.PowerShell';        Cmd = 'pwsh';   VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'Windows Terminal';   Type = 'winget'; Id = 'Microsoft.WindowsTerminal';   Cmd = 'wt';     VersionArgs = '' }
        @{ Area = 'base'; Name = 'uv (Python)';        Type = 'winget'; Id = 'astral-sh.uv';                Cmd = 'uv';     VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'Python 3.13';        Type = 'winget'; Id = 'Python.Python.3.13';          Cmd = 'py';     VersionArgs = '-3.13 --version'; Major = '3.13' }
        @{ Area = 'base'; Name = 'Node.js LTS';        Type = 'winget'; Id = 'OpenJS.NodeJS.LTS';           Cmd = 'node';   VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'Quarto';             Type = 'winget'; Id = 'Posit.Quarto';                Cmd = 'quarto'; VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'Claude Code';        Type = 'winget'; Id = 'Anthropic.ClaudeCode';        Cmd = 'claude'; VersionArgs = '--version' }
        @{ Area = 'base'; Name = 'gitleaks (no subir claves)'; Type = 'winget'; Id = 'Gitleaks.Gitleaks'; Cmd = 'gitleaks'; VersionArgs = 'version' }
        @{ Area = 'base'; Name = 'Bitwarden (gestor de claves)'; Type = 'winget'; Id = 'Bitwarden.Bitwarden' }
        @{ Area = 'base'; Name = 'GitHub Desktop (Git con ventanas)'; Type = 'winget'; Id = 'GitHub.GitHubDesktop'; Optional = $true }
        @{ Area = 'base'; Name = 'Claude (app de escritorio)'; Type = 'winget'; Id = 'Anthropic.Claude'; Optional = $true }
        @{ Area = 'base'; Name = 'ChatGPT (app de escritorio)'; Type = 'winget'; Id = 'OpenAI.ChatGPT'; Optional = $true }
        @{ Area = 'base'; Name = 'Cursor (editor con IA)'; Type = 'winget'; Id = 'Anysphere.Cursor'; Optional = $true }
        @{ Area = 'base'; Name = 'Obsidian (notas del curso)'; Type = 'winget'; Id = 'Obsidian.Obsidian'; Optional = $true }
        @{ Area = 'base'; Name = 'Revo Uninstaller (desinstalar limpio)'; Type = 'winget'; Id = 'RevoUninstaller.RevoUninstaller'; Optional = $true }
        @{ Area = 'base'; Name = 'VS Code: Python';    Type = 'vscode'; Id = 'ms-python.python' }
        @{ Area = 'base'; Name = 'VS Code: Jupyter';   Type = 'vscode'; Id = 'ms-toolsai.jupyter' }
        @{ Area = 'base'; Name = 'VS Code: Quarto';    Type = 'vscode'; Id = 'quarto.quarto' }
        @{ Area = 'base'; Name = 'Cuenta GitHub';      Type = 'web';    Url = 'https://github.com/signup' }
        @{ Area = 'base'; Name = 'Cuenta Planet STEAM (Career GPS)'; Type = 'web'; Url = 'https://www.planetsteam.app/' }

        # ---------------- ANALITICA / BI ----------------
        @{ Area = 'analitica'; Name = 'Power BI Desktop'; Type = 'winget'; Id = 'Microsoft.PowerBI' }
        @{ Area = 'analitica'; Name = 'R';                Type = 'winget'; Id = 'RProject.R' }
        @{ Area = 'analitica'; Name = 'RStudio';          Type = 'winget'; Id = 'Posit.RStudio' }
        @{ Area = 'analitica'; Name = 'DBeaver (SQL)';    Type = 'winget'; Id = 'DBeaver.DBeaver.Community' }
        @{ Area = 'analitica'; Name = 'Tableau Public (escritorio, gratis)'; Type = 'winget'; Id = 'Tableau.Public' }
        @{ Area = 'analitica'; Name = 'MiKTeX (PDF desde Quarto/R)'; Type = 'winget'; Id = 'MiKTeX.MiKTeX'; Cmd = 'miktex'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'analitica'; Name = 'pandas';      Type = 'pip'; Id = 'pandas' }
        @{ Area = 'analitica'; Name = 'numpy';       Type = 'pip'; Id = 'numpy' }
        @{ Area = 'analitica'; Name = 'matplotlib';  Type = 'pip'; Id = 'matplotlib' }
        @{ Area = 'analitica'; Name = 'seaborn';     Type = 'pip'; Id = 'seaborn' }
        @{ Area = 'analitica'; Name = 'plotly';      Type = 'pip'; Id = 'plotly' }
        @{ Area = 'analitica'; Name = 'openpyxl';    Type = 'pip'; Id = 'openpyxl' }
        @{ Area = 'analitica'; Name = 'duckdb';      Type = 'pip'; Id = 'duckdb' }
        @{ Area = 'analitica'; Name = 'polars';      Type = 'pip'; Id = 'polars' }
        @{ Area = 'analitica'; Name = 'streamlit';   Type = 'pip'; Id = 'streamlit' }
        @{ Area = 'analitica'; Name = 'jupyterlab';  Type = 'pip'; Id = 'jupyterlab' }
        @{ Area = 'analitica'; Name = 'ipykernel';   Type = 'pip'; Id = 'ipykernel' }
        @{ Area = 'analitica'; Name = 'VS Code: SQLTools'; Type = 'vscode'; Id = 'mtxr.sqltools' }
        @{ Area = 'analitica'; Name = 'Looker Studio';  Type = 'web'; Url = 'https://lookerstudio.google.com/' }
        @{ Area = 'analitica'; Name = 'Tableau Public'; Type = 'web'; Url = 'https://public.tableau.com/' }

        # ---------------- CIENCIA DE DATOS / ML ----------------
        @{ Area = 'ciencia-datos'; Name = 'pandas';        Type = 'pip'; Id = 'pandas' }
        @{ Area = 'ciencia-datos'; Name = 'numpy';         Type = 'pip'; Id = 'numpy' }
        @{ Area = 'ciencia-datos'; Name = 'scipy';         Type = 'pip'; Id = 'scipy' }
        @{ Area = 'ciencia-datos'; Name = 'statsmodels';   Type = 'pip'; Id = 'statsmodels' }
        @{ Area = 'ciencia-datos'; Name = 'scikit-learn';  Type = 'pip'; Id = 'scikit-learn' }
        @{ Area = 'ciencia-datos'; Name = 'xgboost';       Type = 'pip'; Id = 'xgboost' }
        @{ Area = 'ciencia-datos'; Name = 'lightgbm';      Type = 'pip'; Id = 'lightgbm' }
        @{ Area = 'ciencia-datos'; Name = 'prophet';       Type = 'pip'; Id = 'prophet' }
        @{ Area = 'ciencia-datos'; Name = 'shap';          Type = 'pip'; Id = 'shap' }
        @{ Area = 'ciencia-datos'; Name = 'optuna';        Type = 'pip'; Id = 'optuna' }
        @{ Area = 'ciencia-datos'; Name = 'mlflow';        Type = 'pip'; Id = 'mlflow' }
        @{ Area = 'ciencia-datos'; Name = 'evidently';     Type = 'pip'; Id = 'evidently' }
        @{ Area = 'ciencia-datos'; Name = 'ortools';       Type = 'pip'; Id = 'ortools' }
        @{ Area = 'ciencia-datos'; Name = 'pulp';          Type = 'pip'; Id = 'pulp' }
        @{ Area = 'ciencia-datos'; Name = 'matplotlib';    Type = 'pip'; Id = 'matplotlib' }
        @{ Area = 'ciencia-datos'; Name = 'seaborn';       Type = 'pip'; Id = 'seaborn' }
        @{ Area = 'ciencia-datos'; Name = 'jupyterlab';    Type = 'pip'; Id = 'jupyterlab' }
        @{ Area = 'ciencia-datos'; Name = 'ipykernel';     Type = 'pip'; Id = 'ipykernel' }
        @{ Area = 'ciencia-datos'; Name = 'PyTorch (CPU)'; Type = 'pip'; Id = 'torch' }
        @{ Area = 'ciencia-datos'; Name = 'TensorFlow';    Type = 'pip'; Id = 'tensorflow'; Optional = $true }
        @{ Area = 'ciencia-datos'; Name = 'Julia (juliaup)'; Type = 'winget'; Id = 'Julialang.Juliaup'; Cmd = 'juliaup'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'ciencia-datos'; Name = 'Kaggle';        Type = 'web'; Url = 'https://www.kaggle.com/' }
        @{ Area = 'ciencia-datos'; Name = 'Google Colab';  Type = 'web'; Url = 'https://colab.research.google.com/' }

        # ---------------- INGENIERIA DE DATOS ----------------
        @{ Area = 'ingenieria-datos'; Name = 'Java 17 (para Spark)'; Type = 'winget'; Id = 'Microsoft.OpenJDK.17'; Cmd = 'java'; VersionArgs = '-version'; Major = '17' }
        @{ Area = 'ingenieria-datos'; Name = 'Docker Desktop';       Type = 'winget'; Id = 'Docker.DockerDesktop'; Cmd = 'docker'; VersionArgs = '--version' }
        @{ Area = 'ingenieria-datos'; Name = 'DuckDB CLI';           Type = 'winget'; Id = 'DuckDB.cli';           Cmd = 'duckdb'; VersionArgs = '--version' }
        @{ Area = 'ingenieria-datos'; Name = 'DBeaver (SQL)';        Type = 'winget'; Id = 'DBeaver.DBeaver.Community' }
        @{ Area = 'ingenieria-datos'; Name = 'Databricks CLI';       Type = 'winget'; Id = 'Databricks.DatabricksCLI'; Cmd = 'databricks'; VersionArgs = '--version' }
        @{ Area = 'ingenieria-datos'; Name = 'Astro CLI (Airflow en Docker)'; Type = 'winget'; Id = 'Astronomer.Astro'; Cmd = 'astro'; VersionArgs = 'version' }
        @{ Area = 'ingenieria-datos'; Name = 'Snowflake CLI';        Type = 'winget'; Id = 'Snowflake.SnowflakeCLI'; Cmd = 'snow'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'ingenieria-datos'; Name = 'pgAdmin 4 (PostgreSQL)'; Type = 'winget'; Id = 'PostgreSQL.pgAdmin'; Optional = $true }
        @{ Area = 'ingenieria-datos'; Name = 'MySQL Workbench';  Type = 'winget'; Id = 'Oracle.MySQLWorkbench'; Optional = $true }
        @{ Area = 'ingenieria-datos'; Name = 'SQL Server Management Studio'; Type = 'winget'; Id = 'Microsoft.SQLServerManagementStudio'; Optional = $true }
        @{ Area = 'ingenieria-datos'; Name = 'MongoDB Compass';  Type = 'winget'; Id = 'MongoDB.Compass.Community'; Optional = $true }
        @{ Area = 'ingenieria-datos'; Name = 'PostgreSQL 18 (servidor local)'; Type = 'winget'; Id = 'PostgreSQL.PostgreSQL.18'; Optional = $true }
        @{ Area = 'ingenieria-datos'; Name = 'WSL 2';                Type = 'special'; Id = 'wsl'; Cmd = 'wsl'; VersionArgs = '--version' }
        @{ Area = 'ingenieria-datos'; Name = 'pyspark';          Type = 'pip'; Id = 'pyspark' }
        @{ Area = 'ingenieria-datos'; Name = 'delta-spark';      Type = 'pip'; Id = 'delta-spark' }
        @{ Area = 'ingenieria-datos'; Name = 'dbt-core';         Type = 'pip'; Id = 'dbt-core' }
        @{ Area = 'ingenieria-datos'; Name = 'dbt-duckdb';       Type = 'pip'; Id = 'dbt-duckdb' }
        @{ Area = 'ingenieria-datos'; Name = 'dbt-postgres';     Type = 'pip'; Id = 'dbt-postgres' }
        @{ Area = 'ingenieria-datos'; Name = 'great-expectations'; Type = 'pip'; Id = 'great-expectations' }
        @{ Area = 'ingenieria-datos'; Name = 'duckdb';           Type = 'pip'; Id = 'duckdb' }
        @{ Area = 'ingenieria-datos'; Name = 'polars';           Type = 'pip'; Id = 'polars' }
        @{ Area = 'ingenieria-datos'; Name = 'pandas';           Type = 'pip'; Id = 'pandas' }
        @{ Area = 'ingenieria-datos'; Name = 'sqlalchemy';       Type = 'pip'; Id = 'sqlalchemy' }
        @{ Area = 'ingenieria-datos'; Name = 'psycopg';          Type = 'pip'; Id = 'psycopg'; Spec = 'psycopg[binary]' }
        @{ Area = 'ingenieria-datos'; Name = 'confluent-kafka';  Type = 'pip'; Id = 'confluent-kafka' }
        @{ Area = 'ingenieria-datos'; Name = 'boto3 (AWS)';      Type = 'pip'; Id = 'boto3' }
        @{ Area = 'ingenieria-datos'; Name = 'google-cloud-bigquery'; Type = 'pip'; Id = 'google-cloud-bigquery' }
        @{ Area = 'ingenieria-datos'; Name = 'ipykernel';        Type = 'pip'; Id = 'ipykernel' }
        @{ Area = 'ingenieria-datos'; Name = 'VS Code: SQLTools'; Type = 'vscode'; Id = 'mtxr.sqltools' }
        @{ Area = 'ingenieria-datos'; Name = 'Databricks Free Edition'; Type = 'web'; Url = 'https://www.databricks.com/learn/free-edition' }
        @{ Area = 'ingenieria-datos'; Name = 'BigQuery Sandbox';  Type = 'web'; Url = 'https://console.cloud.google.com/bigquery' }
        @{ Area = 'ingenieria-datos'; Name = 'Snowflake (prueba)'; Type = 'web'; Url = 'https://signup.snowflake.com/' }

        # ---------------- DEVOPS / CLOUD ----------------
        @{ Area = 'devops-cloud'; Name = 'Docker Desktop';   Type = 'winget'; Id = 'Docker.DockerDesktop'; Cmd = 'docker';    VersionArgs = '--version' }
        @{ Area = 'devops-cloud'; Name = 'Terraform';        Type = 'winget'; Id = 'Hashicorp.Terraform';  Cmd = 'terraform'; VersionArgs = 'version' }
        @{ Area = 'devops-cloud'; Name = 'kubectl';          Type = 'winget'; Id = 'Kubernetes.kubectl';   Cmd = 'kubectl';   VersionArgs = 'version --client' }
        @{ Area = 'devops-cloud'; Name = 'Helm';             Type = 'winget'; Id = 'Helm.Helm';            Cmd = 'helm';      VersionArgs = 'version --short' }
        @{ Area = 'devops-cloud'; Name = 'minikube';         Type = 'winget'; Id = 'Kubernetes.minikube';  Cmd = 'minikube';  VersionArgs = 'version --short' }
        @{ Area = 'devops-cloud'; Name = 'AWS CLI';          Type = 'winget'; Id = 'Amazon.AWSCLI';        Cmd = 'aws';       VersionArgs = '--version' }
        @{ Area = 'devops-cloud'; Name = 'Azure CLI';        Type = 'winget'; Id = 'Microsoft.AzureCLI';   Cmd = 'az';        VersionArgs = 'version' }
        @{ Area = 'devops-cloud'; Name = 'Google Cloud CLI'; Type = 'winget'; Id = 'Google.CloudSDK';      Cmd = 'gcloud';    VersionArgs = 'version' }
        @{ Area = 'devops-cloud'; Name = 'WSL 2';            Type = 'special'; Id = 'wsl'; Cmd = 'wsl'; VersionArgs = '--version' }
        @{ Area = 'devops-cloud'; Name = 'k9s (consola de Kubernetes)'; Type = 'winget'; Id = 'Derailed.k9s'; Cmd = 'k9s'; VersionArgs = 'version --short'; Optional = $true }
        @{ Area = 'devops-cloud'; Name = 'Argo CD CLI (GitOps)'; Type = 'winget'; Id = 'argoproj.argocd'; Cmd = 'argocd'; VersionArgs = 'version --client --short'; Optional = $true }
        @{ Area = 'devops-cloud'; Name = 'Terragrunt';       Type = 'winget'; Id = 'Gruntwork.Terragrunt'; Cmd = 'terragrunt'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'devops-cloud'; Name = 'Azure Developer CLI (azd)'; Type = 'winget'; Id = 'Microsoft.Azd'; Cmd = 'azd'; VersionArgs = 'version'; Optional = $true }
        @{ Area = 'devops-cloud'; Name = 'AWS CDK';          Type = 'npm'; Id = 'aws-cdk'; Cmd = 'cdk'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'devops-cloud'; Name = 'VS Code: Terraform';  Type = 'vscode'; Id = 'hashicorp.terraform' }
        @{ Area = 'devops-cloud'; Name = 'VS Code: Kubernetes'; Type = 'vscode'; Id = 'ms-kubernetes-tools.vscode-kubernetes-tools' }
        @{ Area = 'devops-cloud'; Name = 'AWS Free Tier';     Type = 'web'; Url = 'https://aws.amazon.com/free/' }
        @{ Area = 'devops-cloud'; Name = 'Azure (cuenta gratuita)'; Type = 'web'; Url = 'https://azure.microsoft.com/free/' }
        @{ Area = 'devops-cloud'; Name = 'Google Cloud (prueba)';   Type = 'web'; Url = 'https://cloud.google.com/free' }

        # ---------------- IA ----------------
        @{ Area = 'ia'; Name = 'Ollama (LLM local)'; Type = 'winget'; Id = 'Ollama.Ollama'; Cmd = 'ollama'; VersionArgs = '--version' }
        @{ Area = 'ia'; Name = 'LM Studio';          Type = 'winget'; Id = 'ElementLabs.LMStudio'; Optional = $true }
        @{ Area = 'ia'; Name = 'Kiro (AWS)';         Type = 'winget'; Id = 'Amazon.Kiro'; Optional = $true }
        @{ Area = 'ia'; Name = 'Antigravity (Google)'; Type = 'winget'; Id = 'Google.Antigravity'; Optional = $true }
        @{ Area = 'ia'; Name = 'Codex CLI (OpenAI)'; Type = 'npm'; Id = '@openai/codex';      Cmd = 'codex';  VersionArgs = '--version' }
        @{ Area = 'ia'; Name = 'Gemini CLI';         Type = 'npm'; Id = '@google/gemini-cli'; Cmd = 'gemini'; VersionArgs = '--version' }
        @{ Area = 'ia'; Name = 'Promptfoo (evaluar prompts)'; Type = 'npm'; Id = 'promptfoo'; Cmd = 'promptfoo'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'ia'; Name = 'anthropic';          Type = 'pip'; Id = 'anthropic' }
        @{ Area = 'ia'; Name = 'openai';             Type = 'pip'; Id = 'openai' }
        @{ Area = 'ia'; Name = 'google-genai';       Type = 'pip'; Id = 'google-genai' }
        @{ Area = 'ia'; Name = 'langchain';          Type = 'pip'; Id = 'langchain' }
        @{ Area = 'ia'; Name = 'langchain-anthropic'; Type = 'pip'; Id = 'langchain-anthropic' }
        @{ Area = 'ia'; Name = 'langgraph';          Type = 'pip'; Id = 'langgraph' }
        @{ Area = 'ia'; Name = 'llama-index';        Type = 'pip'; Id = 'llama-index' }
        @{ Area = 'ia'; Name = 'crewai';             Type = 'pip'; Id = 'crewai'; Optional = $true }
        @{ Area = 'ia'; Name = 'mcp (SDK)';          Type = 'pip'; Id = 'mcp' }
        @{ Area = 'ia'; Name = 'fastapi';            Type = 'pip'; Id = 'fastapi' }
        @{ Area = 'ia'; Name = 'uvicorn';            Type = 'pip'; Id = 'uvicorn' }
        @{ Area = 'ia'; Name = 'pydantic';           Type = 'pip'; Id = 'pydantic' }
        @{ Area = 'ia'; Name = 'transformers (Hugging Face)'; Type = 'pip'; Id = 'transformers' }
        @{ Area = 'ia'; Name = 'qdrant-client';      Type = 'pip'; Id = 'qdrant-client'; Optional = $true }
        @{ Area = 'ia'; Name = 'SDK SageMaker (AWS)'; Type = 'pip'; Id = 'sagemaker'; Optional = $true }
        @{ Area = 'ia'; Name = 'SDK Azure ML';       Type = 'pip'; Id = 'azure-ai-ml'; Optional = $true }
        @{ Area = 'ia'; Name = 'SDK Vertex AI (GCP)'; Type = 'pip'; Id = 'google-cloud-aiplatform'; Optional = $true }
        @{ Area = 'ia'; Name = 'chromadb';           Type = 'pip'; Id = 'chromadb' }
        @{ Area = 'ia'; Name = 'faiss-cpu';          Type = 'pip'; Id = 'faiss-cpu' }
        @{ Area = 'ia'; Name = 'sentence-transformers'; Type = 'pip'; Id = 'sentence-transformers'; Optional = $true }
        @{ Area = 'ia'; Name = 'ragas';              Type = 'pip'; Id = 'ragas' }
        @{ Area = 'ia'; Name = 'deepeval';           Type = 'pip'; Id = 'deepeval' }
        @{ Area = 'ia'; Name = 'langfuse';           Type = 'pip'; Id = 'langfuse' }
        @{ Area = 'ia'; Name = 'langsmith';          Type = 'pip'; Id = 'langsmith' }
        @{ Area = 'ia'; Name = 'python-dotenv';      Type = 'pip'; Id = 'python-dotenv' }
        @{ Area = 'ia'; Name = 'huggingface_hub (modelos/datasets)'; Type = 'pip'; Id = 'huggingface-hub' }
        @{ Area = 'ia'; Name = 'ipykernel';          Type = 'pip'; Id = 'ipykernel' }
        @{ Area = 'ia'; Name = 'Anthropic Console (API)'; Type = 'web'; Url = 'https://console.anthropic.com/' }
        @{ Area = 'ia'; Name = 'OpenAI Platform (API)';   Type = 'web'; Url = 'https://platform.openai.com/' }
        @{ Area = 'ia'; Name = 'Google AI Studio (Gemini API)'; Type = 'web'; Url = 'https://aistudio.google.com/' }
        @{ Area = 'ia'; Name = 'Hugging Face (token de lectura)'; Type = 'web'; Url = 'https://huggingface.co/settings/tokens' }
        @{ Area = 'ia'; Name = 'Langfuse Cloud';  Type = 'web'; Url = 'https://cloud.langfuse.com/' }
        @{ Area = 'ia'; Name = 'Mistral (modelos abiertos)'; Type = 'web'; Url = 'https://console.mistral.ai/'; Optional = $true }
        @{ Area = 'ia'; Name = 'Qdrant Cloud (base vectorial)'; Type = 'web'; Url = 'https://cloud.qdrant.io/'; Optional = $true }
        @{ Area = 'ia'; Name = 'Deepgram (voz)';  Type = 'web'; Url = 'https://console.deepgram.com/'; Optional = $true }
        @{ Area = 'ia'; Name = 'LiveKit Cloud (agentes de voz)'; Type = 'web'; Url = 'https://cloud.livekit.io/'; Optional = $true }
        @{ Area = 'ia'; Name = 'WhatsApp Cloud API (Meta)'; Type = 'web'; Url = 'https://developers.facebook.com/docs/whatsapp/cloud-api'; Optional = $true }

        # ---------------- WEB / APPS ----------------
        @{ Area = 'web-apps'; Name = 'pnpm';          Type = 'winget'; Id = 'pnpm.pnpm'; Cmd = 'pnpm'; VersionArgs = '--version' }
        @{ Area = 'web-apps'; Name = 'Bruno (probar APIs)'; Type = 'winget'; Id = 'Bruno.Bruno' }
        @{ Area = 'web-apps'; Name = 'Vercel CLI';    Type = 'npm'; Id = 'vercel'; Cmd = 'vercel'; VersionArgs = '--version' }
        @{ Area = 'web-apps'; Name = 'Stripe CLI (webhooks de prueba)'; Type = 'winget'; Id = 'Stripe.StripeCli'; Cmd = 'stripe'; VersionArgs = '--version' }
        @{ Area = 'web-apps'; Name = 'Netlify CLI';   Type = 'npm'; Id = 'netlify-cli'; Cmd = 'netlify'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Wrangler (Cloudflare)'; Type = 'npm'; Id = 'wrangler'; Cmd = 'wrangler'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Railway CLI';   Type = 'npm'; Id = '@railway/cli'; Cmd = 'railway'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Firebase CLI';  Type = 'npm'; Id = 'firebase-tools'; Cmd = 'firebase'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Docker Desktop (Supabase local)'; Type = 'winget'; Id = 'Docker.DockerDesktop'; Cmd = 'docker'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'web-apps'; Name = '.NET SDK 10';   Type = 'winget'; Id = 'Microsoft.DotNet.SDK.10'; Cmd = 'dotnet'; VersionArgs = '--version'; Major = '10'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Java 21 (Spring Boot)'; Type = 'winget'; Id = 'Microsoft.OpenJDK.21'; Cmd = 'java'; VersionArgs = '-version'; Major = '21'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Google Chrome (DevTools)'; Type = 'winget'; Id = 'Google.Chrome'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'VS Code: ESLint';   Type = 'vscode'; Id = 'dbaeumer.vscode-eslint' }
        @{ Area = 'web-apps'; Name = 'VS Code: Prettier'; Type = 'vscode'; Id = 'esbenp.prettier-vscode' }
        @{ Area = 'web-apps'; Name = 'VS Code: Tailwind'; Type = 'vscode'; Id = 'bradlc.vscode-tailwindcss' }
        @{ Area = 'web-apps'; Name = 'VS Code: Astro';    Type = 'vscode'; Id = 'astro-build.astro-vscode' }
        @{ Area = 'web-apps'; Name = 'Supabase CLI'; Type = 'manual'; Cmd = 'supabase'; VersionArgs = '--version'; Hint = 'dentro del proyecto: npm i -D supabase  (o global con Scoop: scoop bucket add supabase https://github.com/supabase/scoop-bucket.git; scoop install supabase)' }
        @{ Area = 'web-apps'; Name = 'Stripe (modo test)';  Type = 'web'; Url = 'https://dashboard.stripe.com/test/dashboard' }
        @{ Area = 'web-apps'; Name = 'Sentry (errores en produccion)'; Type = 'web'; Url = 'https://sentry.io/signup/'; Optional = $true }
        @{ Area = 'web-apps'; Name = 'Cuenta Vercel (Hobby)'; Type = 'web'; Url = 'https://vercel.com/signup' }
        @{ Area = 'web-apps'; Name = 'Cuenta Supabase (free)'; Type = 'web'; Url = 'https://supabase.com/dashboard' }
        @{ Area = 'web-apps'; Name = 'PayPal Developer (sandbox)'; Type = 'web'; Url = 'https://developer.paypal.com/' }

        # ---------------- AUTOMATIZACION ----------------
        @{ Area = 'automatizacion'; Name = 'n8n (local)'; Type = 'npm'; Id = 'n8n'; Cmd = 'n8n'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'automatizacion'; Name = 'clasp (Google Apps Script)'; Type = 'npm'; Id = '@google/clasp'; Cmd = 'clasp'; VersionArgs = '--version' }
        @{ Area = 'automatizacion'; Name = 'Power Automate Desktop'; Type = 'winget'; Id = 'Microsoft.PowerAutomateDesktop'; Optional = $true }
        @{ Area = 'automatizacion'; Name = 'requests';        Type = 'pip'; Id = 'requests' }
        @{ Area = 'automatizacion'; Name = 'httpx';           Type = 'pip'; Id = 'httpx' }
        @{ Area = 'automatizacion'; Name = 'playwright';      Type = 'pip'; Id = 'playwright' }
        @{ Area = 'automatizacion'; Name = 'beautifulsoup4';  Type = 'pip'; Id = 'beautifulsoup4' }
        @{ Area = 'automatizacion'; Name = 'openpyxl';        Type = 'pip'; Id = 'openpyxl' }
        @{ Area = 'automatizacion'; Name = 'gspread (Google Sheets)'; Type = 'pip'; Id = 'gspread' }
        @{ Area = 'automatizacion'; Name = 'slack-sdk';       Type = 'pip'; Id = 'slack-sdk' }
        @{ Area = 'automatizacion'; Name = 'hubspot-api-client'; Type = 'pip'; Id = 'hubspot-api-client' }
        @{ Area = 'automatizacion'; Name = 'python-dotenv';   Type = 'pip'; Id = 'python-dotenv' }
        @{ Area = 'automatizacion'; Name = 'schedule';        Type = 'pip'; Id = 'schedule' }
        @{ Area = 'automatizacion'; Name = 'n8n Cloud';       Type = 'web'; Url = 'https://n8n.io/' }
        @{ Area = 'automatizacion'; Name = 'Make';            Type = 'web'; Url = 'https://www.make.com/' }

        # ---------------- MOVIL ----------------
        @{ Area = 'movil'; Name = 'EAS CLI (Expo, compila en la nube)'; Type = 'npm'; Id = 'eas-cli'; Cmd = 'eas'; VersionArgs = '--version' }
        @{ Area = 'movil'; Name = 'ADB (probar en tu Android por USB)'; Type = 'winget'; Id = 'Google.PlatformTools'; Cmd = 'adb'; VersionArgs = 'version' }
        @{ Area = 'movil'; Name = 'Android Studio (emulador)'; Type = 'winget'; Id = 'Google.AndroidStudio'; Optional = $true }
        @{ Area = 'movil'; Name = 'Flutter SDK'; Type = 'manual'; Cmd = 'flutter'; VersionArgs = '--version'; Hint = 'descarga el SDK de docs.flutter.dev/get-started/install/windows, descomprime en %USERPROFILE%\dev\flutter (sin espacios ni acentos en la ruta) y agrega su carpeta bin al PATH de usuario'; Optional = $true }
        @{ Area = 'movil'; Name = 'Cuenta Expo';     Type = 'web'; Url = 'https://expo.dev/signup' }
        @{ Area = 'movil'; Name = 'Expo Go (app en tu celular)'; Type = 'web'; Url = 'https://expo.dev/go' }

        # ---------------- CIBERSEGURIDAD ----------------
        @{ Area = 'ciberseguridad'; Name = 'Wireshark (trafico de red)'; Type = 'winget'; Id = 'WiresharkFoundation.Wireshark' }
        @{ Area = 'ciberseguridad'; Name = 'Nmap (escaneo de red)';      Type = 'manual'; Cmd = 'nmap'; VersionArgs = '--version'; Hint = 'instalador oficial en nmap.org/download (winget trae una version de 2019); incluye Npcap' }
        @{ Area = 'ciberseguridad'; Name = 'Burp Suite Community';       Type = 'winget'; Id = 'PortSwigger.BurpSuite.Community' }
        @{ Area = 'ciberseguridad'; Name = 'OWASP ZAP';                  Type = 'winget'; Id = 'ZAP.ZAP' }
        @{ Area = 'ciberseguridad'; Name = 'Trivy (vulnerabilidades en contenedores e IaC)'; Type = 'winget'; Id = 'AquaSecurity.Trivy'; Cmd = 'trivy'; VersionArgs = '--version' }
        @{ Area = 'ciberseguridad'; Name = 'bandit (SAST para Python)';  Type = 'pip'; Id = 'bandit' }
        @{ Area = 'ciberseguridad'; Name = 'pip-audit (dependencias)';   Type = 'pip'; Id = 'pip-audit' }
        @{ Area = 'ciberseguridad'; Name = 'scapy (paquetes de red)';    Type = 'pip'; Id = 'scapy' }
        @{ Area = 'ciberseguridad'; Name = 'pandas (analisis de logs)';  Type = 'pip'; Id = 'pandas' }
        @{ Area = 'ciberseguridad'; Name = 'ipykernel';                  Type = 'pip'; Id = 'ipykernel' }
        @{ Area = 'ciberseguridad'; Name = 'PortSwigger Web Security Academy'; Type = 'web'; Url = 'https://portswigger.net/web-security' }
        @{ Area = 'ciberseguridad'; Name = 'TryHackMe (laboratorios)';   Type = 'web'; Url = 'https://tryhackme.com/' }
        @{ Area = 'ciberseguridad'; Name = 'MITRE ATT&CK Navigator';     Type = 'web'; Url = 'https://mitre-attack.github.io/attack-navigator/' }
        @{ Area = 'ciberseguridad'; Name = 'Microsoft Sentinel / Defender (Learn)'; Type = 'web'; Url = 'https://learn.microsoft.com/training/browse/?terms=sentinel'; Optional = $true }

        # ---------------- LENGUAJES Y BACKEND ----------------
        @{ Area = 'programacion'; Name = 'Go';               Type = 'winget'; Id = 'GoLang.Go'; Cmd = 'go'; VersionArgs = 'version' }
        @{ Area = 'programacion'; Name = 'Rust (rustup)';    Type = 'winget'; Id = 'Rustlang.Rustup'; Cmd = 'rustup'; VersionArgs = '--version' }
        @{ Area = 'programacion'; Name = 'Java 21 (Spring Boot / Kotlin)'; Type = 'winget'; Id = 'Microsoft.OpenJDK.21'; Cmd = 'java'; VersionArgs = '-version'; Major = '21' }
        @{ Area = 'programacion'; Name = 'IntelliJ IDEA Community (Java/Kotlin)'; Type = 'winget'; Id = 'JetBrains.IntelliJIDEA.Community'; Optional = $true }
        @{ Area = 'programacion'; Name = '.NET SDK 10 (C#)'; Type = 'winget'; Id = 'Microsoft.DotNet.SDK.10'; Cmd = 'dotnet'; VersionArgs = '--version'; Major = '10' }
        @{ Area = 'programacion'; Name = 'Ruby 3.4';         Type = 'winget'; Id = 'RubyInstallerTeam.RubyWithDevKit.3.4'; Cmd = 'ruby'; VersionArgs = '--version'; Major = '3.4'; Optional = $true }
        @{ Area = 'programacion'; Name = 'PHP 8.4';          Type = 'winget'; Id = 'PHP.PHP.8.4'; Cmd = 'php'; VersionArgs = '--version'; Major = '8.4'; Optional = $true }
        @{ Area = 'programacion'; Name = 'Visual Studio 2022 Community (C#/C++)'; Type = 'winget'; Id = 'Microsoft.VisualStudio.2022.Community'; Optional = $true }
        @{ Area = 'programacion'; Name = 'CMake (C/C++)';    Type = 'winget'; Id = 'Kitware.CMake'; Cmd = 'cmake'; VersionArgs = '--version'; Optional = $true }
        @{ Area = 'programacion'; Name = 'k6 (pruebas de carga)'; Type = 'winget'; Id = 'GrafanaLabs.k6'; Cmd = 'k6'; VersionArgs = 'version' }
        @{ Area = 'programacion'; Name = 'Bruno (probar APIs)'; Type = 'winget'; Id = 'Bruno.Bruno' }
        @{ Area = 'programacion'; Name = 'Postman';          Type = 'winget'; Id = 'Postman.Postman'; Optional = $true }
        @{ Area = 'programacion'; Name = 'MongoDB Compass';  Type = 'winget'; Id = 'MongoDB.Compass.Community'; Optional = $true }
        @{ Area = 'programacion'; Name = 'VS Code: Go';      Type = 'vscode'; Id = 'golang.go' }
        @{ Area = 'programacion'; Name = 'VS Code: rust-analyzer'; Type = 'vscode'; Id = 'rust-lang.rust-analyzer' }
        @{ Area = 'programacion'; Name = 'VS Code: C# Dev Kit'; Type = 'vscode'; Id = 'ms-dotnettools.csdevkit'; Optional = $true }
        @{ Area = 'programacion'; Name = 'VS Code: Java';    Type = 'vscode'; Id = 'vscjava.vscode-java-pack'; Optional = $true }

        # ---------------- PRODUCTO Y ENTERPRISE ----------------
        @{ Area = 'producto'; Name = 'Figma (escritorio)'; Type = 'winget'; Id = 'Figma.Figma' }
        @{ Area = 'producto'; Name = 'Notion';             Type = 'winget'; Id = 'Notion.Notion'; Optional = $true }
        @{ Area = 'producto'; Name = 'Cuenta Figma';       Type = 'web'; Url = 'https://www.figma.com/signup' }
        @{ Area = 'producto'; Name = 'Jira y Confluence (plan gratis)'; Type = 'web'; Url = 'https://www.atlassian.com/software/free' }
        @{ Area = 'producto'; Name = 'Miro (pizarra)';     Type = 'web'; Url = 'https://miro.com/signup/' }
        @{ Area = 'producto'; Name = 'Salesforce Trailhead'; Type = 'web'; Url = 'https://trailhead.salesforce.com/' }
        @{ Area = 'producto'; Name = 'SAP Learning';       Type = 'web'; Url = 'https://learning.sap.com/'; Optional = $true }
    )
}
