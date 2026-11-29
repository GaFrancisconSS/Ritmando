# Ritmando

App de agenda de tarefas diárias feito em Flutter para a ACQA da disciplina Desenvolvimento para Dispositivos Móveis (UNIUBE).

Aluno: Gabriel Franciscon Santos Silva
RA: 1204346

## Funcionalidades

- Cadastro e login com e-mail e senha (Firebase Auth)
- Calendário para escolher o dia
- Lista de tarefas do dia
- Adicionar tarefa (showDialog)
- Marcar tarefa como concluída
- Remover tarefa (lixeira ou arrastando para o lado)
- Pendentes aparecem primeiro e depois as concluídas, as duas em ordem alfabética
- Tela com as tarefas de todos os dias

## Como rodar

O repositório tem só os arquivos .dart (pastas lib e test). Para rodar é preciso colocar eles num projeto Flutter com o Firebase configurado.

### 1. Criar o projeto Flutter

```
flutter create agenda_tarefas
```

Depois copie as pastas lib e test deste repositório para dentro do projeto criado.

### 2. Adicionar as dependências

```
flutter pub add firebase_core:^5.1.0 firebase_auth:^7.0.1 cloud_firestore:^7.1.0
```

### 3. Configurar o Firebase

1. Crie um projeto em https://console.firebase.google.com
2. Em Authentication > Método de login, ative E-mail/senha
3. Em Firestore Database, crie o banco e coloque estas regras (cada usuário só acessa os próprios dados):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /usuarios/{uid}/{documento=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

4. Instale as ferramentas e ligue o app ao projeto (isso gera um novo lib/firebase_options.dart):

```
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

### 4. Rodar

```
flutter pub get
flutter run
```

### Estrutura no Firestore

```
usuarios/{uid}                -> nome, email, criadoEm
usuarios/{uid}/tarefas/{id}   -> titulo, concluida, data, criadaEm
```

Testes:

```
flutter test
```
