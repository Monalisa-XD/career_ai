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

class ResumeBuilderScreen extends ConsumerStatefulWidget {
  const ResumeBuilderScreen({super.key});

  @override
  ConsumerState<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends ConsumerState<ResumeBuilderScreen> {
  int _currentStep = 0;

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _roleController = TextEditingController();
  final _phoneController = TextEditingController();
  final _webController = TextEditingController();
  final _summaryController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _roleController.dispose();
    _phoneController.dispose();
    _webController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  void _autofillFromProfile() {
    final profile = ref.read(profileProvider);
    setState(() {
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _roleController.text = profile.targetRole;
      _summaryController.text =
          'Passionate and results-driven ${profile.targetRole} with a strong foundation in designing, coding, and maintaining robust applications. Experienced in collaborating across cross-functional teams to translate user feedback into highly responsive layouts and efficient workflows. Adept at problem-solving and writing high-quality clean code.';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Autofilled name, email, target role, and summary guidelines!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _generateAISummary() {
    final role = _roleController.text.trim();
    final cleanRole = role.isNotEmpty ? role : 'Software Developer';
    setState(() {
      _summaryController.text =
          'Dynamic and analytical $cleanRole with hands-on experience in building optimized systems and delivering user-centric products. Skilled in modern programming languages, state management architectures, and cross-platform integrations. Demonstrates a strong capability to debug complex environments, improve software performance by key percentages, and work efficiently within agile workflows.';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AI Summary generated successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, ProfileState profile) async {
    final pdf = pw.Document();

    final name = _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : profile.name;
    final email = _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : profile.email;
    final role = _roleController.text.trim().isNotEmpty ? _roleController.text.trim() : profile.targetRole;
    final phone = _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : '+1 (555) 123-4567';
    final website = _webController.text.trim().isNotEmpty ? _webController.text.trim() : 'github.com/explorer';
    final summary = _summaryController.text.trim().isNotEmpty
        ? _summaryController.text.trim()
        : 'Dedicated software engineer seeking to apply development skills to production systems.';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Segment
              pw.Center(
                child: pw.Text(
                  name.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Center(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 4, bottom: 4),
                  child: pw.Text(
                    role,
                    style: pw.TextStyle(
                      fontSize: 14,
                      color: PdfColors.grey700,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  '$email  |  $phone  |  $website',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 12),
                child: pw.Divider(color: PdfColors.grey400, thickness: 1),
              ),

              // Summary
              pw.Text(
                'PROFESSIONAL SUMMARY',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                summary,
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 16),

              // Skills
              pw.Text(
                'CORE TECHNICAL SKILLS',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                profile.skills.join('  •  '),
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.indigo900,
                ),
              ),
              pw.SizedBox(height: 16),

              // Experience
              pw.Text(
                'PROFESSIONAL EXPERIENCE',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              if (profile.experience.isEmpty)
                pw.Text(
                  'No experience logged yet. Add experience details to your Profile history.',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                )
              else
                ...profile.experience.map((exp) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 12),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              exp.title,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                            ),
                            pw.Text(
                              exp.duration,
                              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                            ),
                          ],
                        ),
                        pw.Text(
                          exp.company,
                          style: pw.TextStyle(color: PdfColors.indigo700, fontSize: 9.5, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Bullet(
                          text: exp.description.isNotEmpty
                              ? exp.description
                              : 'Contributed to engineering milestones, verifying code layout correctness and API bounds.',
                          style: const pw.TextStyle(fontSize: 9.5),
                        ),
                      ],
                    ),
                  );
                }),
              pw.SizedBox(height: 8),

              // Education
              pw.Text(
                'EDUCATION & CERTIFICATIONS',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              if (profile.education.isEmpty)
                pw.Text(
                  'No education milestones logged yet. Add education history to your Profile.',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                )
              else
                ...profile.education.map((edu) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              edu.degree,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                            ),
                            pw.Text(
                              edu.year,
                              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                            ),
                          ],
                        ),
                        pw.Text(
                          edu.school,
                          style: const pw.TextStyle(fontSize: 9.5),
                        ),
                      ],
                    ),
                  );
                }),
            ],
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
        title: const Text('AI Resume Builder'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Stepper Indicator Header
            _buildStepperHeader(theme, isDark),
            
            // Expanded content view based on active index step
            Expanded(
              child: IndexedStack(
                index: _currentStep,
                children: [
                  _buildStepPersonal(theme, isDark),
                  _buildStepCredentials(theme, isDark, profile),
                  _buildStepSummary(theme, isDark),
                  _buildStepPreview(profile),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _currentStep == 3
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[950] : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: () => setState(() => _currentStep--),
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox.shrink(),
                  SizedBox(
                    width: 160,
                    child: GradientButton(
                      onPressed: () {
                        setState(() {
                          _currentStep++;
                        });
                      },
                      text: _currentStep == 2 ? 'Compile & Preview' : 'Continue',
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // --- Step layout builders ---

  Widget _buildStepPersonal(ThemeData theme, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Personal Contact',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: _autofillFromProfile,
                icon: const Icon(Icons.autorenew_outlined, size: 16),
                label: const Text(
                  'Autofill Profile',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _roleController,
            decoration: const InputDecoration(
              labelText: 'Target Career Role (e.g. Flutter Developer)',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _webController,
            decoration: const InputDecoration(
              labelText: 'GitHub or Website URL',
              prefixIcon: Icon(Icons.link_outlined),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCredentials(ThemeData theme, bool isDark, ProfileState profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Credentials & Experience',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Your PDF resume will automatically incorporate the following experience logs, educational milestones, and skills registered in your Profile settings.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Skills Compile List',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          GlassCard(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.skills.map((skill) => Chip(label: Text(skill))).toList(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Experiences & Milestones',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...profile.experience.map((exp) => ListTile(
                leading: Icon(Icons.work_outline, color: AppColors.primary),
                title: Text(exp.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${exp.company} (${exp.duration})'),
              )),
          ...profile.education.map((edu) => ListTile(
                leading: Icon(Icons.school_outlined, color: AppColors.secondary),
                title: Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${edu.school} (${edu.year})'),
              )),
        ],
      ),
    );
  }

  Widget _buildStepSummary(ThemeData theme, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Professional Summary',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: _generateAISummary,
                icon: const Icon(Icons.psychology_outlined, size: 16),
                label: const Text(
                  'AI Autocompiler',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _summaryController,
            maxLines: 8,
            style: const TextStyle(height: 1.4),
            decoration: const InputDecoration(
              hintText: 'Type your professional executive summary or click "AI Autocompiler" to generate a tailored pitch...',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepPreview(ProfileState profile) {
    return Scaffold(
      body: PdfPreview(
        build: (format) => _generatePdf(format, profile),
        allowPrinting: true,
        allowSharing: true,
        canChangePageFormat: false,
        canChangeOrientation: false,
        onPrinted: (context) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document printed successfully.')),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          setState(() {
            _currentStep = 0;
          });
        },
        icon: const Icon(Icons.edit),
        label: const Text('Back to Edit'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildStepperHeader(ThemeData theme, bool isDark) {
    final activeColor = AppColors.primary;
    final inactiveColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      color: isDark ? Colors.grey[950] : Colors.grey[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStepIcon(0, Icons.contact_mail_outlined, 'Contact', activeColor, inactiveColor),
          _buildStepLine(inactiveColor),
          _buildStepIcon(1, Icons.badge_outlined, 'Skills', activeColor, inactiveColor),
          _buildStepLine(inactiveColor),
          _buildStepIcon(2, Icons.article_outlined, 'Summary', activeColor, inactiveColor),
          _buildStepLine(inactiveColor),
          _buildStepIcon(3, Icons.picture_as_pdf_outlined, 'Preview', activeColor, inactiveColor),
        ],
      ),
    );
  }

  Widget _buildStepIcon(int index, IconData icon, String label, Color activeColor, Color inactiveColor) {
    final isActive = _currentStep == index;
    final isDone = _currentStep > index;

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? activeColor : (isDone ? AppColors.success : inactiveColor),
          ),
          child: Icon(
            isDone ? Icons.check : icon,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? activeColor : (isDone ? AppColors.success : Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(Color inactiveColor) {
    return Container(
      width: 32,
      height: 2,
      color: inactiveColor,
      margin: const EdgeInsets.only(bottom: 16),
    );
  }
}
