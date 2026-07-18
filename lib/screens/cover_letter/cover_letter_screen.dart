import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../profile/profile_provider.dart';

class CoverLetterScreen extends ConsumerStatefulWidget {
  const CoverLetterScreen({super.key});

  @override
  ConsumerState<CoverLetterScreen> createState() => _CoverLetterScreenState();
}

class _CoverLetterScreenState extends ConsumerState<CoverLetterScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _jobController = TextEditingController();
  final _focusController = TextEditingController();
  final _letterEditController = TextEditingController();

  String _selectedTone = 'Professional';
  final List<String> _tones = ['Professional', 'Confident', 'Enthusiastic', 'Creative'];

  bool _isGenerating = false;
  bool _showResult = false;
  String _generatePhase = '';
  Timer? _generationTimer;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _jobController.dispose();
    _focusController.dispose();
    _letterEditController.dispose();
    _tabController.dispose();
    _generationTimer?.cancel();
    super.dispose();
  }

  void _generateCoverLetter() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isGenerating = true;
      _showResult = false;
      _generatePhase = 'Analyzing target job description...';
    });

    _generationTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _generatePhase = 'Correlating profile skills against keywords...';
      });

      _generationTimer = Timer(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _generatePhase = 'Synthesizing professional letter body...';
        });

        _generationTimer = Timer(const Duration(milliseconds: 1200), () {
          if (!mounted) return;
          final profile = ref.read(profileProvider);
          final text = _buildMockLetterBody(profile);
          setState(() {
            _letterEditController.text = text;
            _isGenerating = false;
            _showResult = true;
          });
        });
      });
    });
  }

  String _buildMockLetterBody(ProfileState profile) {
    final name = profile.name.isNotEmpty ? profile.name : 'Career Explorer';
    final role = profile.targetRole.isNotEmpty ? profile.targetRole : 'Software Developer';
    final focus = _focusController.text.trim();
    
    final greeting = "Dear Hiring Manager,\n\n";
    
    final intro = "I am writing to express my enthusiastic interest in the role matching my qualifications. "
        "With a background as a $role and hands-on milestones in the sector, I am confident in my capability "
        "to bring immediate value to your team.";
        
    final body = "Throughout my education and previous industry milestones, I have honed deep competence in core engineering "
        "patterns. My skills catalog includes ${profile.skills.isNotEmpty ? profile.skills.join(', ') : 'Dart, Flutter, and clean app design'}. "
        "I thrive on collaborating with cross-functional engineering peers to optimize application latency, resolve logic "
        "bottlenecks, and implement scalable feature architectures.";
        
    final focusPhrase = focus.isNotEmpty 
        ? "\n\nParticularly matching your requirements, I bring specialized experience focusing on $focus, aligning with "
            "best coding standards and robust code quality rules."
        : "";
        
    final closing = "\n\nI look forward to discussing how my experiences and technical backgrounds align with your milestones. "
        "Thank you for your time and consideration.\n\nSincerely,\n\n$name";

    return "$greeting$intro\n\n$body$focusPhrase$closing";
  }

  Future<Uint8List> _generatePdfDoc(ProfileState profile) async {
    final pdf = pw.Document();
    final letterText = _letterEditController.text;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.letter,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header Details
                pw.Text(
                  profile.name.toUpperCase(),
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo900),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  profile.targetRole.toUpperCase(),
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
                pw.SizedBox(height: 12),
                pw.Text('Email: ${profile.email}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                pw.SizedBox(height: 2),
                pw.Text('Phone: +1 555-0199 | Portfolios: github.com/explorer', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                pw.Divider(thickness: 1, color: PdfColors.grey300, height: 24),
                
                // Date & Subheading
                pw.Text(
                  DateTime.now().toLocal().toString().split(' ')[0],
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                ),
                pw.SizedBox(height: 16),
                
                // Body Text
                pw.Expanded(
                  child: pw.Text(
                    letterText,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Cover Letter'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isGenerating
              ? _buildGeneratingView(theme, isDark)
              : _showResult
                  ? _buildResultView(theme, isDark, profile)
                  : _buildFormView(theme, isDark),
        ),
      ),
    );
  }

  // --- Form Input View ---
  Widget _buildFormView(ThemeData theme, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create Custom Cover Letter',
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Input target role details and tone. CareerAI will correlate your skills catalog and experience to draft a matching document.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 24),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Job description area
                    TextFormField(
                      controller: _jobController,
                      maxLines: 8,
                      minLines: 3,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a job description' : null,
                      decoration: const InputDecoration(
                        labelText: 'Target Job Description / Requirements',
                        hintText: 'Paste the job posting requirements here...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Tone dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedTone,
                      items: _tones.map((t) {
                        return DropdownMenuItem(value: t, child: Text(t));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedTone = val;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Draft Writing Tone'),
                    ),
                    const SizedBox(height: 16),
                    // Specific focus input
                    TextFormField(
                      controller: _focusController,
                      decoration: const InputDecoration(
                        labelText: 'Key Focus Highlights (Optional)',
                        hintText: 'e.g. Highlight state management or team leadership',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            GradientButton(
              onPressed: _generateCoverLetter,
              text: 'Generate Cover letter',
              icon: Icons.auto_awesome,
            ),
          ],
        ),
      ),
    );
  }

  // --- Loader View ---
  Widget _buildGeneratingView(ThemeData theme, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 32),
            Text(
              'SYNTHESIZING LETTER',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _generatePhase,
              textAlign: TextAlign.center,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  // --- Result Report Tabs View ---
  Widget _buildResultView(ThemeData theme, bool isDark, ProfileState profile) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.edit_note), text: 'Edit Text'),
            Tab(icon: Icon(Icons.picture_as_pdf), text: 'Print & PDF'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Edit text editor
              SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: TextFormField(
                          controller: _letterEditController,
                          maxLines: null,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Letter content...',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    GradientButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cover letter saved to local drafts successfully!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                        setState(() {
                          _showResult = false;
                        });
                      },
                      text: 'Save Draft & Finish',
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _showResult = false;
                      }),
                      child: const Text('Back to Inputs'),
                    ),
                  ],
                ),
              ),

              // Tab 2: PDF Preview
              PdfPreview(
                build: (format) => _generatePdfDoc(profile),
                allowPrinting: true,
                allowSharing: true,
                canChangePageFormat: false,
                canChangeOrientation: false,
                loadingWidget: const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
