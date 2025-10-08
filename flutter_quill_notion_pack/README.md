# Flutter Quill Notion Pack

Um UI kit estilo Notion para Flutter Quill com funcionalidades de drag and drop, blocos interativos e design minimalista.

## Funcionalidades

- ✅ **Editor de título** - Campo de título grande no topo da página
- ✅ **Blocos arrastáveis** - Drag and drop para reorganizar blocos
- ✅ **Seletor de blocos** - Digite `/` para abrir o menu de seleção de blocos
- ✅ **Navegação por teclado** - Use as setas para navegar no seletor de blocos
- ✅ **Tipos de blocos**:
  - Texto simples
  - Títulos (H1, H2, H3)
  - Listas com marcadores
  - Listas numeradas
  - Listas de toggle
  - Citações
  - Código
  - Divisores

## Instalação

Adicione ao seu `pubspec.yaml`:

```yaml
dependencies:
  flutter_quill_notion_pack:
    path: ./flutter_quill_notion_pack
```

## Uso Básico

```dart
import 'package:flutter/material.dart';
import 'package:flutter_quill_notion_pack/flutter_quill_notion_pack.dart';

class MyNotionPage extends StatefulWidget {
  @override
  _MyNotionPageState createState() => _MyNotionPageState();
}

class _MyNotionPageState extends State<MyNotionPage> {
  NotionPage? _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = NotionPage(title: 'Minha Página');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notion-style Editor')),
      body: NotionEditor(
        page: _currentPage,
        onPageChanged: (page) {
          setState(() {
            _currentPage = page;
          });
        },
      ),
    );
  }
}
```

## Como Usar

1. **Adicionar blocos**: Clique no botão "Add a block" ou digite `/` em qualquer campo de texto
2. **Navegar no seletor**: Use as setas ↑↓ para navegar e Enter para selecionar
3. **Arrastar blocos**: Passe o mouse sobre um bloco para ver o ícone de arrastar
4. **Remover blocos**: Delete todo o texto de um bloco para removê-lo
5. **Alterar tipo de bloco**: Use o seletor de blocos (tecla `/`)

## Estrutura do Projeto

```
lib/
├── src/
│   ├── models/
│   │   └── notion_block.dart      # Modelos de dados
│   ├── services/
│   │   └── notion_service.dart    # Serviço de gerenciamento
│   └── widgets/
│       ├── notion_editor.dart     # Editor principal
│       ├── notion_title_field.dart # Campo de título
│       ├── notion_block_widget.dart # Widget de bloco
│       ├── notion_block_editor.dart # Editor de bloco
│       └── notion_block_selector.dart # Seletor de blocos
└── flutter_quill_notion_pack.dart # Exportações principais
```

## Personalização

### Adicionar Novos Tipos de Blocos

1. Adicione o novo tipo ao enum `NotionBlockType` em `notion_block.dart`
2. Implemente o estilo no método `_getTextStyle()` em `notion_block_editor.dart`
3. Adicione a opção no `NotionBlockSelector`

### Estilização

O design segue o padrão minimalista do Notion com:
- Cores neutras (cinza, branco)
- Tipografia clara e hierárquica
- Espaçamentos consistentes
- Sombras sutis para profundidade

## Dependências

- `flutter_quill: ^10.7.0` - Editor de texto rico
- `lucide_icons: ^0.257.0` - Ícones
- `provider: ^6.1.1` - Gerenciamento de estado
- `uuid: ^4.4.0` - Geração de IDs únicos

## Licença

Este projeto está sob a licença MIT.