# Fichas RPG (D&D 5e)

Aplicativo **Flutter** para criação e gerenciamento de fichas de personagens de **Dungeons & Dragons 5ª Edição**, integrado com **Firebase** e assistente de **Inteligência Artificial (Gemini)**.

## Tecnologias Utilizadas

- **Flutter / Dart** (`^3.13.0`)
- **Firebase**:
  - `firebase_core` & `firebase_auth`: Autenticação de usuários (e-mail/senha e Google).
  - `cloud_firestore`: Armazenamento em tempo real das fichas e do histórico da IA.
  - `firebase_ai` & `firebase_app_check`: Assistente de IA com Gemini em streaming.
- **API Pública de D&D 5e** ([dnd5eapi.co](https://www.dnd5eapi.co)): Consulta de raças, classes, subclasses, alinhamentos e magias.
- **Google Fonts** (`google_fonts`):
  - Tema escuro com paleta em **vermelho D&D** e tons de **preto/cinza**, utilizando as fontes pixeladas **Pixelify Sans** e **Press Start 2P**.
  - Fonte **Roboto** nas telas de chat e histórico da IA para melhor legibilidade.

## Funcionalidades

- **Autenticação**: Login e cadastro com persistência de sessão.
- **Gerenciamento de Fichas (CRUD)**:
  - Criação e edição organizadas em abas (**Geral**, **Atributos**, **Equip. & Talentos** e **Magias**).
  - Preenchimento automático a partir da API de D&D (bônus raciais, deslocamento, dado de vida, subclasses) e de **antecedentes sugeridos** (perícias, itens iniciais e talentos), com opção **Outro / Personalizado** e edição livre de todos os campos.
  - Rolagem de atributos (`4d6` descartando o menor) e cálculo automático de PV pela classe e Constituição.
  - Detecção automática de classes e subclasses conjuradoras (conjuradores completos, meio-conjuradores, Bruxo/Pact Magic e subclasses 1/3 como *Eldritch Knight* e *Arcane Trickster*), com opção de ativação manual.
  - Cálculo automático de espaços de magia por círculo, atributo de conjuração, CD, bônus de ataque e limites de truques/magias preparadas ou conhecidas.
  - Seleção de magias da API filtradas por nível ou adição de magias personalizadas.
  - Controle rápido de PV, espaços de magia gastos e **Descanso longo** diretamente na visualização da ficha.
- **Assistente de IA & Histórico**:
  - Chat contínuo com o Gemini (mantido ativo ao navegar entre telas) com opção de vincular um personagem como contexto.
  - Encerramento e salvamento manual da conversa no histórico (ou automático ao sair/pausar o aplicativo).
  - Sugestões e revisão de fichas diretamente pela tela de criação/detalhes.

## Estrutura do Projeto (`lib/`)

```text
lib/
├── main.dart                  # Inicialização do Firebase/App Check e ThemeData global
├── firebase_options.dart      # Configurações do Firebase
├── core/
│   ├── ai_config.dart         # Configurações de IA e App Check
│   └── dnd_regras.dart        # Regras de D&D 5e, antecedentes sugeridos e cálculos de magia
├── models/
│   ├── personagem.dart        # Modelo da ficha de personagem
│   ├── interacao_ia.dart      # Modelo de registro do histórico da IA
│   └── user.dart              # Modelo de usuário
├── services/
│   ├── ai_service.dart        # Integração em streaming com o Gemini
│   ├── dnd_api_service.dart   # Consumo da API pública dnd5eapi.co
│   ├── historico_ia_service.dart
│   ├── personagem_service.dart
│   └── user_service.dart
├── screens/                   # Telas (auth, login, register, menu, fichas, IA e histórico)
└── components/                # Componentes reutilizáveis (botões, campos, ajuda_ia_sheet)
```

## Como Executar

1. Instale as dependências:
   ```bash
   flutter pub get
   ```
2. Execute o aplicativo:
   ```bash
   flutter run
   ```
