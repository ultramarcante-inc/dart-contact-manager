# dart-contact-manager

Aplicação de terminal em Dart para importar e organizar contactos em ficheiros JSON e VCF. Permite localizar números repetidos, comparar duas listas e exportar os resultados.

## Requisitos

- Dart SDK 3.0 ou superior

## Executar

Abra o terminal na pasta do projeto e execute:

```sh
dart run bin/phone_number_parser.dart
```

O programa pede os caminhos dos ficheiros durante a operação. Pode introduzir caminhos absolutos ou relativos à pasta atual do terminal. Também pode arrastar um ficheiro para o terminal para inserir o caminho.

## Funcionalidades

1. **JSON para VCF** — importa uma lista JSON e cria um ficheiro VCF. Pode acrescentar um sufixo opcional ao nome de cada contacto.
2. **Consultar duplicados** — lista números que aparecem mais de uma vez num VCF.
3. **Remover duplicados** — exporta um VCF sem repetir números; mantém a primeira ocorrência.
4. **VCF para JSON** — converte os contactos para uma lista JSON.
5. **Comparar listas** — lê duas listas em JSON ou VCF e exporta para VCF os números exclusivos da lista A, os exclusivos da lista B ou a união das listas.

Os números são comparados depois de remover espaços e sinais de formatação. Números sem indicativo internacional recebem `+258`.

## Formato JSON

O ficheiro deve conter uma lista de objetos. Os campos reconhecidos são `name`, `surname`, `phone`, `createdAt` e `types`:

```json
[
  {
    "name": "Ana",
    "surname": "Mucavele",
    "phone": "+258841234567",
    "createdAt": "2026-01-15T10:30:00.000Z",
    "types": ["CELL"]
  }
]
```

Para compatibilidade, também são aceites `surName`, `telephone`, `created` e números guardados antes do `@` no campo `email`.

## Privacidade dos dados

Os ficheiros de contactos contêm dados pessoais. Não os inclua no repositório. O `.gitignore` exclui ficheiros JSON e VCF locais; antes de publicar, confirme a lista de ficheiros preparados com `git status` e `git diff --cached --name-only`.

## Licença

Ainda não foi definida uma licença. Escolha e adicione uma licença antes de aceitar contribuições ou permitir reutilização pública do código.
