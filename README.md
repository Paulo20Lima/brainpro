# 🧠 BrainPro

> **Foco. Clareza. Resultado.**

**BrainPro** é um aplicativo de produtividade pessoal desenvolvido em **Flutter**. Ele combina gestão de tarefas pela **Matriz de Eisenhower**, a técnica **Pomodoro** com cronômetro integrado, um **calendário de produtividade** no estilo heatmap e **relatórios com exportação em PDF**. Todos os dados ficam guardados localmente no dispositivo, sem necessidade de conta ou conexão com a internet.

<img width="720" height="1280" alt="WhatsApp Image 2026-12-03 at 14 04 11" src="https://github.com/user-attachments/assets/3b1c8c89-25e4-4bfe-b3be-032ea6655d89" />

---

## 📑 Índice

- [Sobre o projeto](#-sobre-o-projeto)
- [Funcionalidades](#-funcionalidades)
- [Mapa de telas](#-mapa-de-telas)
- [Arquitetura](#-arquitetura)
- [Modelo de dados](#-modelo-de-dados)
- [Tecnologias e dependências](#-tecnologias-e-dependências)
- [Plataformas suportadas](#-plataformas-suportadas)
- [Como executar](#-como-executar)
- [Permissões (Android)](#-permissões-android)
- [Limitações conhecidas](#-limitações-conhecidas)
- [Roadmap sugerido](#-roadmap-sugerido)
- [Contribuindo](#-contribuindo)
- [Autor e licença](#-autor-e-licença)

---

## 🎯 Sobre o projeto

O BrainPro nasceu como um **MVP de produtividade** com a proposta de *"foco em começar"*. A ideia central é reduzir a distância entre **saber o que fazer** e **começar a fazer**:

1. Você cadastra tarefas e informa se elas são **importantes** e **urgentes**.
2. O app classifica cada tarefa em um quadrante da Matriz de Eisenhower.
3. Com um toque em **INICIAR TAREFA**, o app escolhe a tarefa mais prioritária e abre um cronômetro de foco.
4. Cada sessão é registrada, alimentando **streaks**, **metas diárias**, **calendário** e **relatórios**.

Os princípios do projeto são:

- **Priorização automática**: o usuário não precisa decidir o que fazer a seguir.
- **Fricção mínima**: começar uma sessão de foco leva um toque.
- **Privacidade**: os dados ficam no aparelho, sem login ou nuvem.
- **Consistência acima de intensidade**: o streak premia o uso diário.

---

## ✨ Funcionalidades

### 1. Gestão de tarefas

Crie, edite, conclua e exclua tarefas. Cada tarefa possui:

| Campo | Descrição |
|---|---|
| **Título** | Texto livre que descreve a tarefa |
| **Categoria** | `Trabalho`, `Estudos`, `Dia a Dia` ou `Outros` (com nome personalizado) |
| **Data de vencimento** | Opcional. Selecionável a partir de hoje |
| **Importante** | Interruptor sim/não |
| **Urgente** | Interruptor sim/não |

Na lista da tela inicial, cada tarefa mostra seu **quadrante** (ex.: `🔥 Fazer agora`), sua categoria e a data de vencimento. Ao marcar o checkbox, a tarefa é concluída, o título é riscado e a data de conclusão é registrada, o que alimenta os relatórios e o calendário.

### 2. Matriz de Eisenhower

A tela **Matriz de Prioridades** organiza as tarefas em um grid 2×2 com base nos interruptores de importância e urgência:

| Quadrante | Critério | Ação sugerida |
|---|---|---|
| 🔥 **Fazer Agora** | Importante + Urgente | Execute imediatamente |
| ⭐ **Planejar** | Importante + Não urgente | Agende um momento |
| ⚡ **Delegar** | Não importante + Urgente | Passe para outra pessoa |
| 🗑 **Eliminar** | Não importante + Não urgente | Remova da sua lista |

### 3. Modo Foco (Pomodoro)

O coração do app. Ao tocar em **INICIAR TAREFA** na tela inicial, o BrainPro escolhe a tarefa a focar segundo a seguinte regra:

1. Se existir uma tarefa **importante e urgente** pendente, ela é escolhida automaticamente.
2. Se houver tarefas **importantes** pendentes (mas nenhuma urgente), o app pede que você escolha entre elas.
3. Caso contrário, a **primeira tarefa pendente** é escolhida.
4. Se não houver nenhuma tarefa pendente, o app sugere criar uma.

Em seguida, você escolhe a duração da sessão: **20, 25, 30 ou 60 minutos**.

Durante a sessão:

- Um cronômetro grande exibe o tempo restante, com botões **PAUSAR / RETOMAR** e **PARAR**.
- A **tela permanece ligada** enquanto o foco está ativo.
- Um **serviço em primeiro plano** mantém a sessão ativa e exibe a notificação *"Modo foco ativo"*.
- Ao terminar (ou ao parar antecipadamente), a sessão é salva e a tarefa ganha +1 foco e os minutos correspondentes.
- A cada sessão concluída, o app incrementa o contador de pomodoros. A cada **4 pomodoros**, o app indica uma **pausa longa (15–30 min)**; nas demais, indica uma **pausa curta (5 min)**.

### 4. Calendário de produtividade

Uma grade mensal com navegação entre meses e um **mapa de calor** que colore cada dia conforme o tempo de foco:

| Minutos focados no dia | Cor |
|---|---|
| Nenhum | Cinza escuro |
| Menos de 20 min | Roxo escuro |
| 20 a 44 min | Roxo médio |
| 45 a 89 min | Roxo vibrante |
| 90 min ou mais | Lilás brilhante |

Dias com atividade são marcados na grade. Ao tocar em um dia, abre-se uma folha inferior com:

- a data por extenso,
- o total de minutos focados,
- a contagem de tarefas **concluídas** e **agendadas** para o dia,
- a lista de cada uma delas.

### 5. Relatórios e insights

A tela **Relatórios** reúne os principais indicadores:

- **Sequência atual** (streak) com o nível de disciplina alcançado.
- **Resumo de tarefas** concluídas.
- **Foco hoje** em minutos.
- **Gráfico dos últimos 7 dias** com o tempo focado em cada dia.
- **Insights automáticos**:
  - 🔥 *Mais produtiva*: a tarefa com mais sessões de foco.
  - ⚠️ *Mais ignorada*: a tarefa pendente com prazo vencido há mais tempo.
- **Próximas tarefas**, com filtro por categoria.

#### Exportação em PDF

O botão **Exportar PDF** gera um relatório de estilo *"Wrapped"* (**"Seu BrainPro Wrapped"**), em tema escuro, contendo:

- sequência atual e nível de disciplina,
- tempo total focado,
- resumo textual (categoria mais focada, melhor e pior dia),
- ranking de dias e tempo por categoria, com gráficos de barras.

O arquivo é salvo como `report.pdf` na pasta de documentos do app. Também é possível **visualizar** (impressão/preview) ou **compartilhar** o PDF pelo sistema.

### 6. Streak, meta diária e recomeço

- **Streak**: número de dias consecutivos com pelo menos uma sessão de foco. Vários focos no mesmo dia contam como um. Pular um dia reinicia a contagem.

  | Dias seguidos | Nível |
  |---|---|
  | 1 a 3 | 🔰 Iniciante |
  | 4 a 7 | ⚡ Consistente |
  | 8 a 14 | 🔥 Focado |
  | 15 a 29 | 🧠 Disciplina |
  | 30 ou mais | 🏆 Elite |

- **Meta diária**: padrão de **60 minutos**, editável tocando no cartão da tela inicial. A tela mostra o **percentual de progresso** (a barra fica verde ao atingir 100%).
- **Recomeçar hoje**: zera o progresso do dia (sessões e conclusões de hoje) sem apagar o histórico de outros dias. *(Veja a ressalva em [Limitações conhecidas](#-limitações-conhecidas).)*

### 7. Notificações e lembretes

- Ao criar ou editar uma tarefa **com vencimento para hoje**, o app envia uma notificação imediata (*"⏰ Tarefa para hoje"*) e agenda um **lembrete às 9h**, caso o horário ainda não tenha passado.
- Ao abrir o app, um resumo informa quantas tarefas vencem hoje.
- Ao **concluir** ou **excluir** uma tarefa, os lembretes pendentes dela são cancelados automaticamente.
- Os lembretes são agendados com precisão e sobrevivem a reinicializações do aparelho (Android).

### 8. Tela "Sobre"

Acessível pelo menu **⋮** na tela inicial. Apresenta o app, explica cada funcionalidade e traz os dados do desenvolvedor.

---

## 🗺 Mapa de telas

| Tela | Como acessar | Descrição |
|---|---|---|
| **Início** | Tela padrão | Resumo do dia, botão *Iniciar tarefa*, meta diária e lista de tarefas |
| **Nova tarefa** | Botão **+** (canto inferior) | Diálogo de criação |
| **Editar tarefa** | Ícone de lápis em cada tarefa | Diálogo de edição |
| **Escolha de duração** | *Iniciar tarefa* → folha inferior | Seleciona 20, 25, 30 ou 60 min |
| **Modo foco** | Após escolher a duração | Cronômetro com pausar/parar |
| **Matriz de Prioridades** | Ícone de grade na barra superior | Tarefas agrupadas por quadrante |
| **Calendário** | Ícone de calendário na barra superior | Heatmap mensal e detalhes do dia |
| **Relatórios** | Ícone de gráfico na barra superior | Estatísticas, insights, PDF e compartilhamento |
| **Sobre** | Menu **⋮** → *Sobre o BrainPro* | Apresentação do app e créditos |

---

## 🏗 Arquitetura

### Estrutura de pastas

```
lib/
├── main.dart                         # Ponto de entrada e tema do app
├── models/
│   ├── task_model.dart               # Entidade Task
│   └── focus_session_model.dart      # Entidade FocusSession
├── database/
│   └── database_helper.dart          # Persistência local (Hive)
├── providers/
│   └── brain_pro_provider.dart       # Estado global e regras de negócio
├── services/
│   ├── notification_service.dart     # Notificações locais e agendamentos
│   ├── dnd_service.dart              # Serviço em primeiro plano do modo foco
│   └── report_service.dart           # Geração do PDF "Wrapped"
└── screens/
    ├── home_screen.dart              # Tela inicial e diálogos de tarefas
    ├── focus_screen.dart             # Cronômetro do modo foco
    ├── eisenhower_screen.dart        # Matriz de prioridades
    ├── calendar_screen.dart          # Calendário e heatmap
    ├── report_screen.dart            # Relatórios e exportação
    └── about_screen.dart             # Sobre o app
```

### Padrão de arquitetura

O projeto segue uma abordagem **MVVM** com o pacote **Provider**:

- **Model**: classes `Task` e `FocusSession`.
- **ViewModel**: `BrainProProvider`, um `ChangeNotifier` que concentra o estado (tarefas, sessões, streak, meta, pomodoros) e as regras de negócio (priorização, cálculo de foco, streak, insights).
- **View**: as telas em `screens/`, que observam o provider com `Provider.of` e disparam ações por meio dos seus métodos.
- **Repositório / acesso a dados**: `DatabaseHelper`, um singleton que encapsula o Hive.
- **Serviços**: classes singleton independentes para notificações, modo foco e geração de relatórios.

### Fluxo de inicialização

```
main()
 ├─ WidgetsFlutterBinding.ensureInitialized()
 ├─ BrainProProvider.init()
 │    ├─ DatabaseHelper.init()          → abre as boxes do Hive
 │    ├─ NotificationService.init()     → configura canais e pede permissão
 │    ├─ carrega tarefas, sessões e configurações
 │    └─ checkTodayTasks()              → resumo de tarefas de hoje
 └─ runApp(MultiProvider → BrainProApp → HomeScreen)
```

### Persistência

O armazenamento usa **Hive** (banco chave-valor NoSQL local) com três boxes:

| Box | Tipo | Conteúdo |
|---|---|---|
| `tasks` | `Map` | Tarefas, indexadas pelo `id` |
| `sessions` | `Map` | Sessões de foco, indexadas pelo `id` |
| `settings` | `String` | Configurações: `streak`, `lastActiveDay`, `dailyGoalMinutes`, `pomodoroCount` |

### Tema visual

O app usa **tema escuro** fixo, com paleta roxa:

| Elemento | Cor |
|---|---|
| Fundo | `#0F0F0F` |
| Cartões e superfícies | `#1C1C1E` |
| Primária / botões | `deepPurpleAccent` |
| Secundária | `purpleAccent` |

---

## 📦 Modelo de dados

### `Task`

| Campo | Tipo | Observação |
|---|---|---|
| `id` | `String` | UUID v4, gerado automaticamente |
| `title` | `String` | Título da tarefa |
| `isDone` | `bool` | Status de conclusão |
| `importance` | `bool` | Importante? |
| `urgency` | `bool` | Urgente? |
| `category` | `String` | Padrão: `"Outros"` |
| `dueDate` | `DateTime?` | Data de vencimento (opcional) |
| `createdAt` | `DateTime` | Data de criação |
| `completedAt` | `DateTime?` | Preenchido ao concluir |
| `focusCount` | `int` | Quantidade de sessões de foco |
| `totalFocusMinutes` | `int` | Minutos totais de foco acumulados |

### `FocusSession`

| Campo | Tipo | Observação |
|---|---|---|
| `id` | `String` | UUID v4 |
| `taskId` | `String` | Tarefa à qual a sessão pertence |
| `startTime` | `DateTime` | Início da sessão |
| `endTime` | `DateTime` | Fim da sessão |
| `durationMinutes` | *getter* | Diferença entre fim e início, em minutos |
| `date` | *getter* | Data (sem hora) usada em estatísticas |

---

## 🧰 Tecnologias e dependências

| Pacote | Versão | Uso no projeto |
|---|---|---|
| `provider` | ^6.1.1 | Gerenciamento de estado (`ChangeNotifier`) |
| `hive` / `hive_flutter` | ^2.2.3 / ^1.1.0 | Banco de dados local |
| `path_provider` | ^2.1.2 | Pasta de documentos para salvar o PDF |
| `uuid` | ^4.3.3 | Geração de identificadores |
| `flutter_local_notifications` | ^18.0.0 | Notificações imediatas e agendadas |
| `timezone` | ^0.9.4 | Conversão de horários para agendamento |
| `flutter_foreground_task` | ^6.1.2 | Serviço em primeiro plano durante o foco |
| `wakelock_plus` | ^1.2.8 | Manter a tela ligada durante o foco |
| `fl_chart` | ^0.66.0 | Gráfico de barras dos últimos 7 dias |
| `pdf` | ^3.10.8 | Montagem do relatório em PDF |
| `printing` | ^5.12.0 | Visualização e impressão do PDF |
| `share_plus` | ^7.2.2 | Compartilhamento do PDF |
| `flutter_launcher_icons` *(dev)* | ^0.13.1 | Geração dos ícones do app |
| `flutter_lints` *(dev)* | ^5.0.0 | Regras de análise estática |

**Requisito de SDK:** Dart `^3.7.0`, utilizando o canal *stable* do Flutter.

---

## 🖥 Plataformas suportadas

O repositório contém as pastas de runner para todas as plataformas abaixo:

| Plataforma | Pasta | Observações |
|---|---|---|
| Android | `android/` | Plataforma principal: notificações agendadas e modo foco em primeiro plano |
| iOS | `ios/` | Notificações locais e persistência funcionam; o modo foco em primeiro plano é voltado ao Android |
| Web | `web/` | Interface e persistência via navegador; recursos nativos (notificações agendadas, serviço em primeiro plano) não se aplicam |
| macOS | `macos/` | Estrutura gerada pelo Flutter |
| Linux | `linux/` | Estrutura gerada pelo Flutter |
| Windows | `windows/` | Estrutura gerada pelo Flutter |

> ℹ️ O repositório não documenta quais plataformas foram testadas. Considere o **Android** como alvo validado e trate as demais como experimentais.

---

## 🚀 Como executar

### Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) no canal **stable**, com Dart `^3.7.0`.
- Ferramentas da plataforma de destino:
  - **Android**: Android Studio ou Android SDK e um emulador ou dispositivo físico.
  - **iOS / macOS**: Xcode (somente em macOS).

Confira a instalação com:

```bash
flutter doctor
```

### Instalação e execução

```bash
# 1. Clone o repositório
git clone <url-do-repositorio>
cd brainpro

# 2. Instale as dependências
flutter pub get

# 3. Execute no dispositivo ou emulador disponível
flutter run
```

Para escolher uma plataforma específica, use `flutter run -d <dispositivo>` (por exemplo `-d chrome`, `-d windows` ou o ID de um emulador Android). Use `flutter devices` para listar os dispositivos disponíveis.

### Gerar builds de produção

```bash
flutter build apk --release        # Android (APK)
flutter build appbundle --release  # Android (AAB para a Play Store)
flutter build ios --release        # iOS (requer macOS e Xcode)
flutter build web --release        # Web
flutter build windows --release    # Windows
```

### Regenerar ícones

Os ícones são gerados a partir de `assets/icon/brainpro.jpeg`, conforme configurado no `pubspec.yaml`:

```bash
dart run flutter_launcher_icons
```

---

## 🔐 Permissões (Android)

Declaradas em `android/app/src/main/AndroidManifest.xml`:

| Permissão | Motivo |
|---|---|
| `POST_NOTIFICATIONS` | Exibir notificações (obrigatória a partir do Android 13) |
| `RECEIVE_BOOT_COMPLETED` | Restaurar os lembretes agendados após reiniciar o aparelho |
| `USE_EXACT_ALARM` | Agendar o lembrete das 9h com precisão |
| `FOREGROUND_SERVICE` | Manter a sessão de foco ativa em segundo plano |

O serviço em primeiro plano é declarado com o tipo `dataSync`.

---

## ⚠️ Limitações conhecidas

Esta seção registra o que foi identificado na leitura do código e ainda não está correto ou completo:

1. **O modo foco não ativa o "Não Perturbe" do sistema.** O `DndService` apenas inicia um serviço em primeiro plano com a notificação *"Modo foco ativo"*, mantém a tela ligada e não bloqueia notificações de outros apps. O nome `DndService` sugere um comportamento que não existe.
2. **O tempo de foco inclui as pausas.** A duração de uma sessão é calculada entre o início e o fim do relógio, sem descontar o tempo em pausa.
3. **"Recomeçar hoje" não é persistente para sessões.** As sessões de hoje são removidas apenas da memória; no banco elas permanecem. Ao reabrir o app, elas voltam a contar no progresso do dia. Já as conclusões de tarefas são desfeitas e salvas normalmente.
4. **Relatório PDF com valores fixos.** A "evolução mensal: +42%" vem da função `_fakeMonthlyEvolution()`, que retorna sempre o mesmo número. A seção *Evolução* do PDF exibe apenas o texto *"Evolução crescente"*, sem gráfico.
5. **Pausas não são cronometradas.** As pausas curtas e longas aparecem apenas como mensagens após a sessão; não há temporizador de pausa.
6. **Teste automatizado quebrado.** `test/widget_test.dart` é o template padrão do Flutter (contador), que referencia `MyApp`, inexistente no projeto. Portanto, `flutter test` falhará.
7. **Edição de tarefa com data já vencida.** O seletor de data usa `firstDate` igual a hoje; ao editar uma tarefa com vencimento passado, o `initialDate` fica anterior ao mínimo permitido, o que pode gerar erro ao abrir o seletor.
8. **A Matriz de Prioridades mostra também as tarefas concluídas.** Não há filtro por status nos quadrantes.
9. **Sem sincronização nem backup.** Os dados ficam apenas no aparelho. Não há exportação de dados brutos (apenas o PDF).
10. **Interface somente em português (pt-BR).** Textos e formatos de data estão fixados nesse idioma.
11. **Identificadores de pacote padrão.** O pacote Android ainda é `com.example.brainpro`, e o nome de exibição do iOS está como `Brainpro`. Ajuste antes de publicar nas lojas.
12. **Descrição do `manifest.json` web** ainda é o texto padrão do Flutter (*"A new Flutter project."*).

---

## 👤 Autor

**Desenvolvido por Paulo Lima**
📧 paulo20lima@outlook.com


---

<p align="center">Feito com 🧠 para quem quer mais foco na vida.</p>
