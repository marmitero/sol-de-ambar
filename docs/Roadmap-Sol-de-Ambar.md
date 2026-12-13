# Sol de Âmbar
## Da versão 0.4.2 ao primeiro mundo persistente
Roadmap de produto e desenvolvimento • 13 de dezembro de 2026

A proposta é lançar um RPG de ação para Windows com caçadas em campo aberto, equipamentos que mudam a forma de jogar, uma economia entre jogadores e disputas pelo controle das rotas de âmbar. O modo solo continua disponível sem conta.

O primeiro grande teste será simples de entender. Dois jogadores derrubam o mesmo inimigo, recebem o saque correto, fecham o jogo e voltam no dia seguinte com os itens intactos. Esse teste deve passar muito antes de anunciar uma data.

## Como ler o plano
01–03   Direção, referências e ponto de partida.  
04–07   Equipamentos, combate, mundo e servidor.  
08–10   Comunidade, economia, guerra e operação.  
11–13   Testes públicos, lançamento e produção.  
14   Referências e decisões.

Cada versão abaixo é uma proposta. Quantidades, prazos e capacidade são metas para validação. O único produto existente considerado aqui é a 0.4.2.

# A identidade do jogo
## Três referências, três decisões
**Metin2 • Um motivo para voltar ao campo.** A relação entre guildas, serviços e ferreiros inspira oficinas comunitárias. No Vale, surtos de âmbar alteram temporariamente uma região. Jogadores defendem trabalhadores, combatem criaturas e levam materiais à oficina de Ana. Quem chega no meio pode contribuir e ganhar uma parte proporcional.

**Cabal Online • Domínio do combate.** A referência de combos e modos de batalha orienta a Trama Solar. Alternar ações no momento certo acumula calor para uma habilidade especial. Um erro perde parte do bônus. Ataques simples continuam úteis para quem prefere jogar com menos comandos.

**RF Online • Disputa com consequência econômica.** A guerra por objetivos e mineração inspira a Guerra das Nascentes. Três companhias disputam o fluxo de âmbar. A vitória abre uma rota de escolta temporária, sem retirar dos perdedores o acesso a materiais essenciais.

## A rotina que queremos testar
**Em 15 minutos**, concluir uma caçada, comparar uma peça e preparar a próxima saída. **Em uma hora**, explorar com amigos, concluir uma expedição e vender excedentes. **Em uma semana**, avançar uma especialização e ajudar a guilda a financiar uma caravana.

## Limites criativos
Conservar o nome, o universo, os personagens e os mapas próprios. Usar Sidekick modular, animações Quaternius e ambientes Poly Haven. Evitar cópias de mapas, interfaces, personagens ou progressões exatas das referências.

# Onde estamos
## Base conferida na 0.4.2
O pacote para Windows usa Godot 4.5.1. A Vila do Poço reúne serviços e dá acesso contínuo ao Prado do Sol, Pedras de Sal, Mata Seca, Santuário, Câmara de Vidro e Desfiladeiro Azul. Os três chefes atuais são o Rei sem Sombra, a Guardiã de Vidro e o Regente do Vendaval.

Há personalização, níveis, ouro, reforço de traje, coleta, fabricação, missões, esquiva, minimapa e mapa aéreo. As Botas do Vento concedem uma melhoria permanente. A correção da moldura do mapa ainda precisa de confirmação visual em Windows.

## O que impede abrir um servidor público
**Autoridade.** O anfitrião simula os inimigos. O cliente envia posição e dano calculado localmente. O limite de dano e as verificações atuais não garantem a integridade de uma economia pública.

**Persistência.** O perfil vale1.json mistura aparência e progresso. A coleta e as recompensas são individuais. A configuração ENet permite um anfitrião e sete convidados. A capacidade real em rede ainda não foi medida.

**Manutenção.** As 1.519 linhas de main.gd concentram simulação, interface, rede, conteúdo e testes. Separar por etapas, mantendo uma versão jogável depois de cada mudança.

## Critério de entrada na 0.5
Arquivar o ZIP aprovado, criar perfis de teste iniciante e avançado e validar em duas máquinas. Registrar vídeo de dez minutos, FPS, tempo de abertura e consumo de memória. Testar a câmera, a coleta, os três chefes e os mapas em 720p e 1080p. Usar o i7-4770 sem GPU dedicada como candidato ao perfil leve.

# 0.5 • Equipamento e saque
## Primeiro ciclo de entregas
**0.5.0 — Base segura.** Separar catálogo de dados, inventário e cálculo de atributos. Dar versão ao salvamento, copiar o original e migrar um perfil antigo duas vezes sem duplicar bônus. Preservar o reforço atual como maestria de Ana e as Botas do Vento como conquista permanente.

**0.5.1 — Itens individuais.** Começar com arma, torso, cabeça, botas, anel e amuleto. Cada cópia recebe identificador, modelo, raridade, modificadores, dono e vínculo. Produzir 18 modelos iniciais. Limitar os atributos a ataque, vida, defesa, chance crítica e recuperação de energia.

**0.5.2 — Mochila e personagem.** Abrir equipamento com P. Permitir comparar, equipar, remover, bloquear e vender. Exibir mudanças de atributos antes de confirmar. Separar aparência e efeito. Testar combinações com elmo, cabelo e ombreiras reais do Sidekick.

**0.5.3 — Saque.** Comum, incomum, raro e épico. O chefe concede material garantido e chance de peça especial. Após cinco vitórias sem a peça desejada, testar troca por fragmentos. Mochila cheia envia itens a uma reserva recuperável.

**0.5.4 — Prova online.** Rodar servidor dedicado Godot sem interface e dois clientes de teste sem tela de login. O servidor decide acerto, morte, sorteio e dono do item. Gravar a recompensa no PostgreSQL com uma chave única por encontro e jogador.

## Aprovar quando
Repetir 100 ciclos de equipar e remover sem acumular efeitos. Derrubar a conexão durante o saque e repetir a solicitação. A mesma recompensa aparece uma única vez após reiniciar o servidor. Cada cliente enxerga o equipamento correto do outro.

# 0.6 • Combate e estilos
## Três formas de jogar com o mesmo personagem
**0.6.1 — Guardião.** Combate próximo, bloqueio, proteção de aliado e provocação. Começar com um estilo completo e uma luta de referência contra o Regente. Medir tempo de resposta, leitura dos golpes e tempo para vencer.

**0.6.2 — Errante.** Mobilidade e dano em movimento. Marcar um alvo, reposicionar e consumir a marca no instante adequado. **Arcanista.** Controle de área, cura curta, escudo e explosão retardada. Cada estilo deve concluir a campanha sozinho.

**0.6.3 — Trama Solar.** Por estilo, entregar ataque básico, quatro habilidades ativas, duas passivas e uma técnica especial. Oferecer uma escolha por especialização nos níveis 10 e 20. Permitir testar e redefinir escolhas com um treinador na vila.

**0.6.4 — Sensação de combate.** Sincronizar impacto e animação, encerrar deslizamentos, tornar sinais de perigo legíveis por forma e cor e oferecer redução de efeitos e tremor. Manter a câmera livre e a esquiva Q. Incluir atalhos configuráveis e seleção de alvo.

**0.6.5 — Regras compartilhadas.** O cliente prevê movimento e apresenta efeitos. O servidor decide alcance, energia, recarga, colisão e dano. Reutilizar os mesmos dados e regras em solo, preservando a execução offline.

## Aprovar quando
Os três estilos vencem o mesmo chefe com equipamento equivalente. Comparar tempos medianos de dez tentativas por estilo e investigar desvios acima de 20%. Com latência simulada de 150 ms, uma habilidade confirmada consome energia uma vez e o aviso de perigo permite reação.

# 0.7 • Mundo vivo
## Distribuição proposta para os níveis 1–30
**1–5 | Vila e Prado.** Lia ensina coleta e combate. Ivo apresenta consumíveis. Ana introduz a primeira troca de equipamento. A primeira decisão de construção do personagem acontece na primeira sessão.

**6–10 | Pedras de Sal e Mata Seca.** Introduzir patrulhas, inimigos à distância, elites e ressurgência por acampamento. Variar posições válidas e impedir reaparecimento sobre jogadores ou em áreas seguras.

**11–15 | Santuário e Câmara.** Encadear os três selos, o Rei e a Guardiã. Conservar as recompensas anteriores. Usar pistas no terreno e no diário para evitar seguir apenas a seta.

**16–20 | Desfiladeiro Azul.** Reforçar a história de Nara. Acrescentar escolta de sobreviventes e um encontro opcional de grupo. O Regente permanece como teste de mobilidade.

**21–25 | Salinas de Nácar.** Expandir a leste com canais rasos, depósitos de sal e um porto comercial. Marés alteram atalhos, mantendo sempre uma rota terrestre. Chefe proposto, a Matriarca de Sal.

**26–30 | Serra da Cinza.** Subir por duas rotas, entre forjas abandonadas e minas. Apresentar as companhias rivais e a primeira nascente disputada. Chefe proposto, o Fundidor.

## Entregas e aprovação
0.7.1 divide o mundo em células. 0.7.2 entrega diário e eventos. 0.7.3 e 0.7.4 entregam uma região cada. Percorrer tudo sem portões, telas de troca ou quedas pelo chão. Regenerar o mapa aéreo e testar a posição de 20 referências com erro inferior a um metro. Faixas de nível orientam a dificuldade e não bloqueiam a exploração.

# 0.8 • Servidor persistente
## Caminho de uma ação online
O cliente Godot envia a intenção. O servidor dedicado identifica a sessão, valida o estado e simula a ação. Só depois de gravar uma mudança econômica ele confirma a recompensa. Clientes próximos recebem o resultado relevante para a região.

**0.8.1 — Desacoplar o anfitrião.** Mover monstros, coleta, chefes, contratos e eventos para o servidor. Introduzir relógio de simulação e sincronização por áreas de interesse. A saída do primeiro jogador não encerra o mundo.

**0.8.2 — Personagens.** Contas apenas para o modo online, recuperação de acesso e até três personagens por conta. Começar com convites na alfa. Manter o personagem local em arquivo separado. Permitir copiar a aparência, sem importar moedas, equipamentos ou níveis locais.

**0.8.3 — Banco.** Separar conta, personagem, posição, inventário, equipamento, missões, coleções e registro de operações. Usar transações para transferências e restrições de unicidade para itens. Registrar versões de esquema, rotinas de cópia e restauração.

**0.8.4 — Reconexão.** Retomar a sessão após uma queda curta. Invalidar presença duplicada e recuperar posição segura após reinício. Testar duas tentativas simultâneas de acessar o mesmo personagem.

## Aprovar quando
Dez jogadores entram, mudam de região, coletam e enfrentam um chefe. Desligar um cliente, reiniciar o servidor e conferir inventário, saldo, missões e posição. Repetir sob 1% de perda de pacotes. Só ampliar a arquitetura se medições justificarem outro serviço ou linguagem.

# 0.9 • Comunidade e mercado
## Multijogador com propósito
**0.9.1 — Grupos de até cinco.** Convites, líder substituível, vida e localização dos aliados, marcadores e reconexão. Crédito por dano, cura, proteção e objetivos. Saque pessoal em expedições e regras visíveis antes da entrada.

**0.9.2 — Convivência.** Amigos, bloqueio, conversa local, grupo, guilda e mensagens privadas. Adicionar denúncia com contexto, limite de frequência, equipe de moderação e canal de recurso antes da beta pública.

**0.9.3 — Profissões.** Mineração e botânica alimentam ferraria e alquimia. Três famílias de receitas por profissão. Reforço inicial garantido. Em patamares altos, usar fragmentos e progresso acumulado. Mostrar custo, chance e resultado mínimo.

**0.9.4 — Comércio.** Primeiro troca direta com dupla confirmação. Depois mercado com busca, anúncio, prazo, taxa e histórico. Item anunciado sai temporariamente da mochila. Mudança na oferta cancela a confirmação. Começar sem envio de ouro por correio.

**0.9.5 — Guildas.** Criar nome, emblema, cargos, registro de entradas e contribuições. A primeira obra coletiva é uma oficina de caravanas. Adiar depósito compartilhado até validar permissões e auditoria.

## Aprovar quando
Simular duas compras concorrentes do último item, cancelamento durante pagamento e queda de conexão. Conferir que o total de moedas mudou apenas pelas taxas. Monitorar ouro criado e gasto, preços medianos e tempo para adquirir o conjunto inicial. Testar grupo com jogadores novos e veteranos.

# 0.10 • Expedições e conflito
## Conteúdo para quem alcançou o nível máximo
**0.10.1 — Galerias do Eco.** Expedição para três a cinco jogadores. Escolher qual veio estabilizar primeiro muda os inimigos da sala final. A versão de aprendizado ensina os sinais de perigo. A veterana acrescenta objetivos opcionais.

**0.10.2 — Observatório Azul.** A equipe orienta refletores enquanto evita rajadas. O chefe alterna alvos. Permitir recompor o grupo após desconexão. As entradas partem de locais físicos, sem instalar portais nas divisas do mundo.

**0.10.3 — Evento aberto.** A Caravana Partida pede escolta, reparo e defesa. Qualquer jogador da área pode entrar. Usar o evento para medir concentração de jogadores e distribuição de recompensas antes da guerra.

**0.10.4 — PvP voluntário.** Duelos por consentimento e arena com atributos normalizados. A campanha e a coleta básica continuam protegidas. Nenhum equipamento cai na derrota. Separar ajustes de habilidades para PvE e PvP.

**0.10.5 — Guerra das Nascentes.** Três companhias temporárias, partidas de 20 minutos e três objetivos. Pontuar por controle e escolta. Distribuir equipes por população e força dos grupos. A vitória libera uma escolta extra e cosméticos. Impedir acúmulo permanente de vantagens.

## Aprovar quando
Testar primeiro 5 × 5 × 5, depois 10 × 10 × 10. Medir abandono, concentração de vitórias, desempenho e contribuição de suporte. Se faltarem 15 inscritos, iniciar a defesa cooperativa da nascente. Não condicionar o lançamento à guerra de grande escala.

# 0.11 • Preparação operacional
## Como manter o mundo aberto após a estreia
**Desempenho.** Definir máquinas reais de referência. Meta inicial de 30 FPS em 720p no perfil leve e 60 FPS em 1080p no normal. Medir também os 1% de quadros mais lentos na vila, em chefes e na guerra. Reduzir sombras, vegetação e efeitos antes de comprometer avisos de perigo.

**Rede.** Começar com simulação a 20 atualizações por segundo. O orçamento por atualização é 50 ms. Buscar percentil 95 abaixo de 40 ms e medir atrasos acumulados. Reavaliar a frequência a partir dos testes. Simular concentração de todos os participantes no mesmo local.

**Distribuição.** Separar desenvolvimento, homologação e produção. Versionar cliente, protocolo, conteúdo e banco. Entregar instalador ou atualizador com verificação de integridade, recuperação de download e retorno à versão anterior. Manter a distribuição manual em ZIP como alternativa.

**Operação.** Hospedar inicialmente próximo ao público brasileiro, condicionado às medições. Acompanhar sessões, erros, latência, economia e filas. Implantar alertas e plantão. Testar restauração em ambiente isolado com meta de até 60 minutos e perda máxima de cinco minutos de progresso geral. Conciliar transações econômicas antes de reabrir.

**Publicação.** Revisar licenças de Sidekick, Quaternius, Poly Haven e objetos herdados. Separar arquivos de produção e distribuição pública. Preparar termos, privacidade, suporte, conduta e processo de exclusão de conta para revisão especializada.

## Aprovar quando
Simular uma atualização defeituosa, restaurar uma cópia e validar cinco perfis de referência. Registrar responsáveis, duração, custo por pico de jogadores e instruções para voltar ao ar.

# 0.12–0.14 • Alfa e betas
## Aumentar a população por evidência
**0.12 — Alfa fechada.** Convidar 10–20 pessoas. Testar 10 simultâneas por duas horas em máquinas e conexões diferentes. Observar a primeira sessão sem orientar o jogador. Registrar onde ele se perde e quantos conseguem equipar uma peça e terminar o primeiro contrato.

**0.13 — Beta fechada.** Buscar 30 e depois 50 simultâneos. Executar dois eventos de concentração, simular desconexões e manter o processo ativo por 24 horas. Conferir vendas, atividades de guilda e recuperação de sessão. Publicar as regras de reinício do progresso antes dos convites.

**0.14 — Beta aberta.** Metas progressivas de 75 e 100 simultâneos, sujeitas à infraestrutura. Manter teste prolongado de 72 horas com picos programados. Simular 125% do limite pretendido em homologação. Usar jogadores reais para testar legibilidade, economia e diversão.

## Painel de aprovação proposto
**Integridade.** Zero duplicação conhecida, perda de transação confirmada ou acesso ao personagem errado. Incidentes graves bloqueiam promoção.

**Estabilidade.** Alvo de 99,5% das sessões sem encerramento inesperado em pelo menos 500 sessões. Reportar amostra e duração. Reconexão bem-sucedida em 95 de 100 quedas simuladas.

**Experiência.** Pelo menos 8 de 10 novatos completam o primeiro contrato sem instrução externa. Medir tempo até o primeiro grupo e retorno no dia seguinte. Investigar a causa de abandono antes de alterar recompensas.

**Capacidade.** Se apenas 50 simultâneos forem sustentáveis, limitar a estreia a essa faixa, com fila e comunicação clara. Não divulgar 100 vagas pela simples existência da meta.

# 1.0 • Lançamento multiplayer
## O que precisa estar disponível no primeiro dia
Um mundo persistente em português, cliente Windows, solo independente, três estilos, níveis 1–30, seis espaços de equipamento, duas regiões novas e pelo menos cinco chefes de campo. Meta de 24 missões autorais, oito contratos rotativos, duas expedições, grupos, guildas, profissões e mercado.

A arena e a Guerra das Nascentes entram apenas se passarem nos testes. Se a produção atrasar, cortar primeiro a guerra, depois a segunda expedição e a segunda região. Ajustar a curva de níveis e anunciar o escopo efetivamente aprovado.

## Sequência de abertura
**D–30.** Confirmar orçamento para três meses, equipe de suporte, licenças, população testada e política de progresso. Recomendo encerrar os personagens de teste antes da estreia e manter apenas recompensas cosméticas anunciadas. Preservar os perfis solo.

**D–7.** Congelar conteúdo. Publicar requisitos, controles e horários de Brasília. Fazer ensaio de abertura, fila, atualização e recuperação. Conferir instalador em máquina limpa.

**D–1.** Gerar cópia verificada, confirmar responsáveis e testar login, criação, combate, saque, comércio, saída e retorno. Impedir a abertura se persistir perda de dados ou falha crítica.

**D0.** Liberar convites em ondas de 25%, 50% e 100% da capacidade aprovada. Aguardar 30 minutos e revisar indicadores entre ondas. Suspender novas entradas se o servidor não acompanhar a simulação. Se houver inconsistência econômica, interromper trocas e reconciliar os registros.

**D+1 a D+7.** Priorizar estabilidade e suporte. Publicar correções e medir filas, sessões, preços e retenção. Evitar novas mecânicas até estabilizar a primeira semana.

# Produção e acompanhamento
## Estimativa inicial em ciclos de duas semanas
Cenário de planejamento com duas pessoas em engenharia, uma em arte e conteúdo e apoio parcial de testes e operação. As faixas abaixo representam esforço de calendário sequencial para essa equipe. Não há equipe confirmada ou data prometida.

**0.5–0.6 • 8 a 12 ciclos.** Sistemas de RPG, primeira sessão em servidor dedicado e três estilos. A primeira demonstração de saque compartilhado deve ocorrer ainda na 0.5.

**0.7–0.8 • 10 a 16 ciclos.** Produção das regiões, células, migrações e persistência. Engenharia de servidor pode seguir em paralelo à construção dos mapas.

**0.9–0.11 • 12 a 20 ciclos.** Economia, grupos, guildas, expedições, conflito e operação. Avaliar o custo real de infraestrutura a cada aumento de população.

**0.12–1.0 • 6 a 12 ciclos.** Alfa, betas, correções e abertura gradual. Total de referência de 36 a 60 ciclos, equivalentes a 72–120 semanas sequenciais. Reestimar após os dois primeiros ciclos e a primeira alfa. Em desenvolvimento individual, reduzir o escopo antes de assumir esse calendário.

## Próximos dois ciclos
**Ciclo 1.** Arquivar a versão estável, validar em Windows, extrair inventário, versionar saves e testar a migração com três perfis. Em paralelo, iniciar servidor sem interface com dois personagens.

**Ciclo 2.** Demonstrar a queda de um amuleto, comparação, troca de equipamento e retorno após reinício. Registrar o cálculo de dano antes e depois. Só expandir o catálogo após o teste.

Cada lote termina com pacote jogável, notas, riscos, teste reproduzível e decisão de aprovação. Uma falha que afete o progresso volta para o lote atual.

# Referências e decisões
## Material usado
**Base interna.** SolDeAmbar-0.4.2-Windows.zip, em especial Codigo/main.gd, projeto Godot, documentação de execução e testes de mapa. Os procedimentos automáticos anteriores não substituem a validação visual em Windows nem um teste entre máquinas independentes.

**Metin2 • Gameforge.** A documentação de guildas descreve serviços e ferreiros ligados à organização dos jogadores. Orientou a proposta de oficinas e objetivos comuns.
https://en-wiki.metin2.gameforge.com/index.php?title=Guilds

**Cabal Online • PlayThisGame.** A atualização Demon King Patron documenta opções de combos no modo de batalha. Inspirou a ideia de aprofundar o domínio da sequência de ações.
https://cabal.playthisgame.com/en/News/Content/7794

**RF Online • documentação comunitária.** A descrição da Chip War registra conflito recorrente entre três equipes e fases associadas à mineração. É uma referência de mecânica, com variações possíveis entre servidores.
https://rfonlinemod.github.io/documentation/modules/chip-war.html

## Decisões que ainda precisam de dados
O número de jogadores, o limite de nível, a equipe, os custos de hospedagem e os tempos de produção são hipóteses. A decisão de hospedar com uma ou várias instâncias depende de testes de carga. A monetização fica fora do caminho crítico. Se houver loja, priorizar cosméticos sem vantagem competitiva.

O projeto mantém o mundo aberto sem arcos de divisa, o mapa aéreo, a câmera livre, a personalização Sidekick e a execução local. Versões futuras devem voltar a testar essas escolhas.
