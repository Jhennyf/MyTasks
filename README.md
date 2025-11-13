🚀 MyTasks

Aplicativo Flutter de exemplo para gerenciar tarefas pessoais com três estratégias de persistência local — ideal para comparar comportamento, vantagens e limitações de cada abordagem.

## Principais recursos
- 📱 3 abas independentes: SharedPreferences, File e SQLite
- 🎯 MVVM com `Provider` (ex.: `TaskViewModel`)
- 🎨 Tema customizado (tons rosa & amarelo claro) e fontes via `google_fonts`

## Abordagens de persistência
- **SharedPreferences** — armazena uma lista serializada em JSON (rápido e simples).
- **File (tasks.json)** — grava/recupera JSON em arquivo local (diretório de documentos do app).
- **SQLite** (`sqflite` / `sqflite_common_ffi`) — tabela `tasks(id, title, done)` com CRUD completo. No desktop usamos `sqflite_common_ffi`.

## Como rodar (desenvolvimento)
1. Tenha o Flutter SDK instalado e configurado.
2. No diretório do projeto:

```bash
cd "c:/Users/jhenn/OneDrive/Documentos/OrganizadorTarefas/MyTasks"
flutter pub get
flutter run          # emulador Android ou dispositivo físico
# ou para Windows (desktop):
flutter run -d windows
```
