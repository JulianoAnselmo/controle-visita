📱 RotaCerta — Gestao de Visitas e Roteiro Comercial

Sistema mobile desenvolvido para vendedores de campo que precisam organizar sua rotina de visitas, garantir frequencia de atendimento aos clientes e acompanhar sua produtividade diaria mesmo sem conexao com a internet.

Problema que resolve

Vendedores que atuam em multiplas cidades e atendem clientes presencialmente ou via WhatsApp frequentemente perdem controle sobre:

- quais clientes visitar no dia
- periodicidade de contato
- pendencias de dias anteriores
- historico de interacoes

O RotaCerta resolve isso centralizando toda a rotina comercial em um fluxo simples, rapido e eficiente.

Funcionalidades principais

- Roteiro semanal inteligente (associacao de cidades a dias da semana)
- Tela Meu Dia com pendentes e atendidos
- Check rapido de atendimento (presencial, WhatsApp ou ligacao)
- Alerta de pendencias anteriores
- Cadastro completo de clientes
- Historico de interacoes
- Acoes rapidas (WhatsApp, telefone, Maps)
- Importacao via CSV
- Offline-first
- Notificacoes diarias
- Multiusuario com autenticacao

Arquitetura e tecnologias

- Flutter (Android)
- SQLite / Drift
- Firebase Auth
- Cloud Firestore
- SharedPreferences

Objetivo do projeto

Criar uma solucao simples, rapida e confiavel para aumentar a disciplina comercial e garantir que nenhum cliente fique sem atendimento dentro da periodicidade definida.

Diferenciais

- Foco total em produtividade no dia a dia
- Interface simples e orientada a acao
- Funciona 100% offline
- Pensado para uso real em campo

Configuracao de administrador (dados demo)

Para habilitar a tela administrativa de populacao de dados demo sem expor emails/UIDs no codigo:

- Crie o documento `configuracoes/admins/usuarios/{uid}` no Firestore para cada usuario administrador.
- O `{uid}` deve ser o UID real do usuario no Firebase Auth.
- O documento pode conter qualquer campo (ex.: `ativo: true`), pois a verificacao usa apenas a existencia.

Isso remove a necessidade de manter dados pessoais hardcoded no app e nas regras.
