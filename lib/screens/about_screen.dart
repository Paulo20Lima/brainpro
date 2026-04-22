import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ─── cores ───────────────────────────────────────────────
  static const _bg = Color(0xFF0A0A0F);
  static const _card = Color(0xFF13131A);
  static const _purple = Color(0xFF7C3FE8);
  static const _purpleLight = Color(0xFFAB6FFF);
  static const _accent = Color(0xFF47C5FF);
  static const _green = Color(0xFF3DDB85);
  static const _orange = Color(0xFFFF8A47);
  static const _red = Color(0xFFFF4F6B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            // ── HERO APPBAR ──────────────────────────────────
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              backgroundColor: _bg,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gradiente de fundo
                    Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0, -0.3),
                          radius: 1.2,
                          colors: [Color(0xFF2A1060), Color(0xFF0A0A0F)],
                        ),
                      ),
                    ),
                    // Círculos decorativos
                    Positioned(
                      top: -40,
                      right: -40,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _purple.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: -30,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _accent.withOpacity(0.06),
                        ),
                      ),
                    ),
                    // Conteúdo
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [_purple, _accent],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _purple.withOpacity(0.5),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.psychology,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'BrainPro',
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  ShaderMask(
                                    shaderCallback:
                                        (b) => const LinearGradient(
                                          colors: [_purple, _accent],
                                        ).createShader(b),
                                    child: const Text(
                                      'Foco. Clareza. Resultado.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Um sistema completo de produtividade baseado em '
                            'ciência comportamental e gestão de tempo comprovada.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white54,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── CONTEÚDO ─────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── COMO FUNCIONA ──
                  _sectionLabel('COMO FUNCIONA'),
                  const SizedBox(height: 10),
                  _overviewCard(),
                  const SizedBox(height: 28),

                  // ── TAREFAS ──
                  _sectionLabel('TAREFAS'),
                  const SizedBox(height: 10),
                  _featureCard(
                    icon: Icons.task_alt,
                    color: _green,
                    title: 'Gestão Inteligente de Tarefas',
                    body:
                        'Crie tarefas com título, categoria, data de vencimento e '
                        'nível de importância e urgência. O BrainPro usa essas '
                        'informações para calcular automaticamente a prioridade de '
                        'cada item, mostrando o que realmente merece sua atenção agora.',
                    tags: ['Categorias', 'Datas', 'Prioridade automática'],
                  ),
                  const SizedBox(height: 12),

                  // ── MATRIZ EISENHOWER ──
                  _sectionLabel('MATRIZ DE EISENHOWER'),
                  const SizedBox(height: 10),
                  _eisenhowerCard(),
                  const SizedBox(height: 28),

                  // ── POMODORO / FOCO ──
                  _sectionLabel('MODO FOCO (POMODORO)'),
                  const SizedBox(height: 10),
                  _featureCard(
                    icon: Icons.timer,
                    color: _accent,
                    title: 'Técnica Pomodoro Integrada',
                    body:
                        'A técnica Pomodoro divide o trabalho em blocos de tempo '
                        'concentrado (normalmente 25 minutos) separados por pausas '
                        'curtas. Isso reduz a fadiga mental, melhora o foco e torna '
                        'tarefas grandes menos intimidadoras.\n\n'
                        'O BrainPro rastreia cada sessão, acumula o tempo total '
                        'focado por tarefa e registra automaticamente quando você '
                        'completou 4 pomodoros — sugerindo uma pausa longa de '
                        '15-30 minutos para recuperação cognitiva.',
                    tags: [
                      '20, 25, 30 ou 60 min',
                      'Pausa automática',
                      'Histórico de sessões',
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── CALENDÁRIO ──
                  _sectionLabel('CALENDÁRIO'),
                  const SizedBox(height: 10),
                  _featureCard(
                    icon: Icons.calendar_month,
                    color: _orange,
                    title: 'Heatmap de Produtividade',
                    body:
                        'Visualize seus padrões de foco ao longo do mês com um '
                        'mapa de calor visual. Dias com mais foco aparecem em roxo '
                        'mais intenso — como o GitHub faz com commits.\n\n'
                        'Toque em qualquer dia para ver o tempo focado, as tarefas '
                        'concluídas e tudo que estava agendado para aquela data.',
                    tags: ['Heatmap', 'Tarefas do dia', 'Histórico completo'],
                  ),
                  const SizedBox(height: 28),

                  // ── RELATÓRIOS ──
                  _sectionLabel('RELATÓRIOS'),
                  const SizedBox(height: 10),
                  _featureCard(
                    icon: Icons.bar_chart,
                    color: _purpleLight,
                    title: 'Análises e Insights Reais',
                    body:
                        'Acompanhe sua evolução com dados reais: tempo focado nos '
                        'últimos 7 dias, distribuição de foco por categoria, streak '
                        'de dias ativos e muito mais.\n\n'
                        'O BrainPro também identifica sua tarefa mais produtiva '
                        '(baseada em sessões de foco) e a mais procrastinada '
                        '(baseada em prazo vencido), dando clareza sobre onde agir.',
                    tags: ['Gráficos', 'Streak', 'Insights automáticos'],
                  ),
                  const SizedBox(height: 12),
                  _exportCard(),
                  const SizedBox(height: 28),

                  // ── STREAK ──
                  _sectionLabel('STREAK E META DIÁRIA'),
                  const SizedBox(height: 10),
                  _featureCard(
                    icon: Icons.local_fire_department,
                    color: _red,
                    title: 'Consistência é o Superpoder',
                    body:
                        'O streak conta quantos dias consecutivos você realizou '
                        'pelo menos uma sessão de foco. Pesquisas mostram que '
                        'manter uma sequência diária é mais eficaz que sessões '
                        'longas e espaçadas.\n\n'
                        'Defina sua meta de minutos diários e acompanhe o progresso '
                        'em tempo real com a barra de progresso na tela principal.',
                    tags: [
                      'Streak diário',
                      'Meta personalizável',
                      'Barra de progresso',
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── NOTIFICAÇÕES ──
                  _sectionLabel('LEMBRETES'),
                  const SizedBox(height: 10),
                  _featureCard(
                    icon: Icons.notifications_active,
                    color: _orange,
                    title: 'Notificações Inteligentes',
                    body:
                        'Ao adicionar uma tarefa com prazo para hoje, o BrainPro '
                        'envia um lembrete imediato e agenda uma notificação para '
                        'as 9h caso você ainda não tenha visto. Ao concluir ou '
                        'deletar a tarefa, os lembretes são cancelados automaticamente.',
                    tags: [
                      'Lembrete imediato',
                      'Agendado para 9h',
                      'Auto-cancelamento',
                    ],
                  ),
                  const SizedBox(height: 36),

                  // ── DIVISOR ──
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          _purple.withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── RODAPÉ ──
                  _footer(),
                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  WIDGETS
  // ═══════════════════════════════════════════════════════

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: _purple,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _purpleLight,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _overviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          _overviewItem(
            Icons.check_box_outlined,
            'Crie tarefas',
            'com prioridade, categoria e prazo',
            _green,
          ),
          _overviewDivider(),
          _overviewItem(
            Icons.grid_view_rounded,
            'Organize pela Matriz de Eisenhower',
            'e saiba exatamente o que fazer agora',
            _purple,
          ),
          _overviewDivider(),
          _overviewItem(
            Icons.timer_outlined,
            'Foque com o Pomodoro',
            'sessões cronometradas que rastreiam seu progresso',
            _accent,
          ),
          _overviewDivider(),
          _overviewItem(
            Icons.calendar_month_outlined,
            'Acompanhe no Calendário',
            'veja padrões de foco dia a dia',
            _orange,
          ),
          _overviewDivider(),
          _overviewItem(
            Icons.bar_chart_rounded,
            'Analise seus Relatórios',
            'insights reais sobre sua produtividade',
            _purpleLight,
          ),
        ],
      ),
    );
  }

  Widget _overviewItem(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.white38),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewDivider() =>
      const Divider(color: Colors.white10, height: 1, thickness: 1);

  Widget _featureCard({
    required IconData icon,
    required Color color,
    required String title,
    required String body,
    required List<String> tags,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white60,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags.map((tag) => _tag(tag, color)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _eisenhowerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _purple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.grid_4x4, color: _purple, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Matriz de Eisenhower',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Criada pelo presidente americano Dwight D. Eisenhower e '
            'popularizada pelo livro "Os 7 Hábitos das Pessoas Altamente Eficazes", '
            'essa matriz divide qualquer tarefa em quatro quadrantes:',
            style: TextStyle(fontSize: 13, color: Colors.white60, height: 1.65),
          ),
          const SizedBox(height: 16),
          // Grade 2x2
          Column(
            children: [
              Row(
                children: [
                  _quadrant(
                    '🔥 Fazer Agora',
                    'Importante + Urgente',
                    'Execute imediatamente.',
                    const Color(0xFFFF4F6B),
                  ),
                  const SizedBox(width: 8),
                  _quadrant(
                    '⭐ Planejar',
                    'Importante + Não urgente',
                    'Agende um momento.',
                    const Color(0xFF47C5FF),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _quadrant(
                    '⚡ Delegar',
                    'Não importante + Urgente',
                    'Passe para outra pessoa.',
                    const Color(0xFFFF8A47),
                  ),
                  const SizedBox(width: 8),
                  _quadrant(
                    '🗑 Eliminar',
                    'Não importante + Não urgente',
                    'Remova da sua lista.',
                    Colors.grey,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'O BrainPro usa importância e urgência definidas por você para '
            'classificar cada tarefa automaticamente e sugerir qual iniciar '
            'ao tocar em "Iniciar agora".',
            style: TextStyle(fontSize: 12, color: Colors.white38, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _quadrant(String title, String sub, String action, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sub,
              style: const TextStyle(fontSize: 10, color: Colors.white38),
            ),
            const SizedBox(height: 6),
            Text(
              action,
              style: const TextStyle(fontSize: 11, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _exportCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_purple.withOpacity(0.15), _accent.withOpacity(0.08)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _purple.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _purple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              color: _purpleLight,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Exportar relatório em PDF',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Gere um PDF completo com gráficos, insights, tarefas e '
                  'evolução mensal. Compartilhe ou salve onde quiser.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white38,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer() {
    return Column(
      children: [
        // Logo minimalista
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_purple, _accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _purple.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 30),
          ),
        ),
        const SizedBox(height: 16),

        // Nome e versão
        const Center(
          child: Text(
            'BrainPro',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: ShaderMask(
            shaderCallback:
                (b) => const LinearGradient(
                  colors: [_purple, _accent],
                ).createShader(b),
            child: const Text(
              '2026',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Card do dev
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_purple, _accent],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Desenvolvido por',
                        style: TextStyle(fontSize: 11, color: Colors.white38),
                      ),
                      Text(
                        'Paulo Lima',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: Colors.white10, height: 1),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(
                    const ClipboardData(text: 'paulo20lima@outlook.com'),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.email_outlined,
                      size: 15,
                      color: Colors.white38,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'paulo20lima@outlook.com',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white60,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.copy, size: 13, color: _purple.withOpacity(0.7)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Feito com 🧠 para quem quer mais foco na vida.',
            style: TextStyle(fontSize: 12, color: Colors.white24),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
