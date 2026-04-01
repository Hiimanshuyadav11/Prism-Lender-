import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/palette.dart';
import '../../providers/app_providers.dart';
import '../loans/loan_journey_screen.dart';

enum _VoicePhase { idle, listening, processing, response }

class VoiceAssistantScreen extends ConsumerStatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  ConsumerState<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAssistantScreen> with SingleTickerProviderStateMixin {
  _VoicePhase _phase = _VoicePhase.idle;
  String _transcript = '';
  String _response = '';
  final TextEditingController _typed = TextEditingController();
  final List<String> _agentLog = [];
  Timer? _demoTimer;

  @override
  void dispose() {
    _demoTimer?.cancel();
    _typed.dispose();
    super.dispose();
  }

  Future<void> _startDemoFlow() async {
    setState(() {
      _phase = _VoicePhase.listening;
      _transcript = '';
    });
    await Future<void>.delayed(const Duration(milliseconds: 400));
    const chunks = ['mujhe ', 'loan ', 'chahiye'];
    for (final c in chunks) {
      if (!mounted) return;
      setState(() => _transcript += c);
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (!mounted) return;
    setState(() => _phase = _VoicePhase.processing);
    _runSwarmDemo();
  }

  void _runSwarmDemo() {
    _agentLog.clear();
    const agents = [
      ('Cashflow Oracle', '₹12.4K/day'),
      ('Customer Genome', '340 unique'),
      ('Network Cartographer', 'running'),
      ('Risk Sentinel', 'running'),
      ('Tax Intelligence', '92% match'),
    ];
    var i = 0;
    _demoTimer?.cancel();
    _demoTimer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (i < agents.length) {
        setState(() {
          _agentLog.add('✅ ${agents[i].$1}: ${agents[i].$2}');
        });
        i++;
      } else {
        t.cancel();
        setState(() {
          _phase = _VoicePhase.response;
          _response =
              'Rajesh ji, aapki dukaan ka analysis ho gaya hai. Aap ₹2,00,000 tak ke loan ke liye eligible hain...';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(personaBundleProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            setState(() {
              _phase = _VoicePhase.idle;
              _transcript = '';
              _response = '';
              _agentLog.clear();
            });
          },
        ),
        title: const Text('Voice Assistant'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (_phase) {
          _VoicePhase.idle => _buildIdle(),
          _VoicePhase.listening => _buildListening(),
          _VoicePhase.processing => _buildProcessing(),
          _VoicePhase.response => _buildResponse(context),
        },
      ),
    );
  }

  Widget _buildIdle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Mic dabayein — demo mode mein text bhi likh sakte hain.'),
        const SizedBox(height: 16),
        TextField(
          controller: _typed,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Yahan type karein (demo)',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            if (_typed.text.trim().isNotEmpty) {
              setState(() => _transcript = _typed.text.trim());
              _startDemoFlow();
            } else {
              _startDemoFlow();
            }
          },
          icon: const Icon(Icons.mic),
          label: const Text('Listen / Demo'),
        ),
      ],
    );
  }

  Widget _buildListening() {
    return Column(
      children: [
        _VoiceOrb(listening: true),
        const SizedBox(height: 16),
        _WaveformBars(active: true),
        const SizedBox(height: 16),
        const Text('Bol rahe hain... sunein'),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: PrismPalette.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: PrismPalette.primary.withValues(alpha: 0.3)),
          ),
          child: Text(_transcript, style: Theme.of(context).textTheme.titleMedium),
        ),
        const Spacer(),
        TextButton(onPressed: () => setState(() => _phase = _VoicePhase.processing), child: const Text('Tap to stop')),
      ],
    );
  }

  Widget _buildProcessing() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Aapka sawal samajh gaye...'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: PrismPalette.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(_transcript, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _SwarmVisualizer(agentLog: _agentLog),
        ),
        const Text('Processing...'),
      ],
    );
  }

  Widget _buildResponse(BuildContext context) {
    return ListView(
      children: [
        const Text('Your Query'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: PrismPalette.surface, borderRadius: BorderRadius.circular(12)),
          child: Text(_transcript),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: PrismPalette.success.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.volume_up, color: PrismPalette.success),
                  SizedBox(width: 8),
                  Text('SPEAKING...', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Text(_response),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LOAN OFFER', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Pre-Approved: ₹2,00,000'),
                const Text('Interest: 14.5% p.a.'),
                const Text('Tenure: 12 months'),
                const Text('EMI: ₹18,200/month'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton(onPressed: () {}, child: const Text('View KFS')),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LoanJourneyScreen())),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _phase = _VoicePhase.idle),
                child: const Text('Ask More'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(onPressed: () {}, child: const Text('Home'))),
          ],
        ),
      ],
    );
  }
}

class _VoiceOrb extends StatelessWidget {
  const _VoiceOrb({required this.listening});

  final bool listening;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: listening
              ? [PrismPalette.listeningRed, PrismPalette.warning]
              : [PrismPalette.primary, PrismPalette.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: (listening ? PrismPalette.listeningRed : PrismPalette.primary).withValues(alpha: 0.45),
            blurRadius: 24,
          ),
        ],
      ),
      child: const Icon(Icons.mic, color: Colors.white, size: 48),
    );
  }
}

class _SwarmVisualizer extends StatefulWidget {
  const _SwarmVisualizer({required this.agentLog});

  final List<String> agentLog;

  @override
  State<_SwarmVisualizer> createState() => _SwarmVisualizerState();
}

class _SwarmVisualizerState extends State<_SwarmVisualizer> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const agents = [
      ('CF', 'Cashflow Oracle', Color(0xFF2196F3)),
      ('CG', 'Customer Genome', Color(0xFF4CAF50)),
      ('NC', 'Network Cartographer', Color(0xFFFFC107)),
      ('RS', 'Risk Sentinel', Color(0xFFF44336)),
      ('TI', 'Tax Intelligence', Color(0xFF9C27B0)),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: PrismPalette.primary.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text('SWARM VISUALIZER', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final centerX = constraints.maxWidth * 0.7;
                final centerY = constraints.maxHeight * 0.5;
                final agentY = constraints.maxHeight / agents.length;

                return Stack(
                  children: [
                    // Edges
                    for (var i = 0; i < agents.length; i++)
                      CustomPaint(
                        painter: _EdgePainter(
                          start: Offset(60, agentY * (i + 0.5)),
                          end: Offset(centerX, centerY),
                          color: agents[i].$3,
                          complete: widget.agentLog.length > i,
                        ),
                      ),
                    // Agent nodes
                    for (var i = 0; i < agents.length; i++)
                      Positioned(
                        left: 20,
                        top: agentY * i + 20,
                        child: _AgentNode(
                          code: agents[i].$1,
                          name: agents[i].$2,
                          color: agents[i].$3,
                          status: i >= widget.agentLog.length ? 'queued' : i == widget.agentLog.length - 1 ? 'computing' : 'complete',
                        ),
                      ),
                    // Swarm Underwriter
                    Positioned(
                      left: centerX - 32,
                      top: centerY - 32,
                      child: _SwarmNode(complete: widget.agentLog.length >= agents.length),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Agent Status Stream
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: PrismPalette.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              itemCount: widget.agentLog.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(widget.agentLog[i], style: Theme.of(context).textTheme.bodySmall),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgentNode extends StatelessWidget {
  const _AgentNode({required this.code, required this.name, required this.color, required this.status});

  final String code;
  final String name;
  final Color color;
  final String status;

  @override
  Widget build(BuildContext context) {
    final icon = switch (status) {
      'queued' => '⏳',
      'computing' => '⚡',
      'complete' => '✅',
      _ => '○',
    };

    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: status == 'complete' ? color : Colors.grey,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(child: Text(icon, style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(height: 4),
        Text(code, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        Text(name, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}

class _SwarmNode extends StatefulWidget {
  const _SwarmNode({required this.complete});

  final bool complete;

  @override
  State<_SwarmNode> createState() => _SwarmNodeState();
}

class _SwarmNodeState extends State<_SwarmNode> with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _spin,
      builder: (context, child) {
        return Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: widget.complete
                ? const LinearGradient(colors: [Color(0xFFE0E0E0), Color(0xFFFFD700)])
                : const LinearGradient(colors: [Colors.grey, Colors.grey]),
            boxShadow: [
              BoxShadow(color: (widget.complete ? const Color(0xFFFFD700) : Colors.grey).withValues(alpha: 0.5), blurRadius: 16),
            ],
          ),
          child: Transform.rotate(
            angle: widget.complete ? 0 : _spin.value * 2 * math.pi,
            child: const Icon(Icons.sync, color: Colors.white, size: 32),
          ),
        );
      },
    );
  }
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter({required this.start, required this.end, required this.color, required this.complete});

  final Offset start;
  final Offset end;
  final Color color;
  final bool complete;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo((start.dx + end.dx) / 2, start.dy, end.dx, end.dy);

    canvas.drawPath(path, paint);

    if (complete) {
      // Draw data packet
      final packetPos = Offset.lerp(start, end, 0.5)!;
      canvas.drawCircle(packetPos, 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _WaveformBars extends StatelessWidget {
  const _WaveformBars({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(28, (i) {
          final h = active ? 8.0 + math.sin(i * 0.4) * 18 + (i % 3) * 4 : 6.0;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              width: 4,
              height: h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [PrismPalette.primary, Color(0xFF00E5FF)],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
