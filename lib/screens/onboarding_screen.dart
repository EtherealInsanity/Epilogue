import 'package:flutter/material.dart';
import '../services/orv_service.dart';
import '../services/storage_permission_service.dart';
import '../services/storage_service.dart';
import '../theme/epilogue_theme.dart';

class OnboardingScreen extends StatefulWidget {
  final StorageService storageService;
  final VoidCallback onCompleted;

  const OnboardingScreen({
    super.key,
    required this.storageService,
    required this.onCompleted,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Step 1: Permissions
  bool _storageGranted = false;

  // Step 2: New vs Existing User
  bool _isExistingUser = false;

  // Step 3: Starting Kit
  final TextEditingController _nameController = TextEditingController(text: 'Kim Dokja');
  String _selectedSponsor = ''; // '' = Independent
  String _selectedAttribute = 'Reader';
  String _selectedSkill = 'Weapons Training';

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    final granted = await StoragePermissionService.requestStoragePermission();
    if (mounted) {
      setState(() => _storageGranted = granted);
    }
  }

  Future<void> _finishOnboarding() async {
    final state = widget.storageService.loadOrvState();
    final name = _nameController.text.trim().isEmpty ? 'Unnamed Incarnation' : _nameController.text.trim();

    final unlockedAttrs = List<String>.from(state.unlockedAttributes);
    if (!unlockedAttrs.contains(_selectedAttribute)) {
      unlockedAttrs.add(_selectedAttribute);
    }

    final unlockedSkills = List<String>.from(state.unlockedSkills);
    if (!unlockedSkills.contains(_selectedSkill)) {
      unlockedSkills.add(_selectedSkill);
    }
    final equippedSkills = List<String>.from(state.equippedSkills);
    if (!equippedSkills.contains(_selectedSkill)) {
      equippedSkills.add(_selectedSkill);
    }

    final updated = state.copyWith(
      incarnationName: name,
      sponsor: _selectedSponsor,
      constellationModifier: _selectedSponsor.isNotEmpty ? '' : state.constellationModifier,
      unlockedAttributes: unlockedAttrs,
      equippedAttribute: _selectedAttribute,
      unlockedSkills: unlockedSkills,
      equippedSkills: equippedSkills,
      hasCompletedOnboarding: true,
    );
    await widget.storageService.saveOrvState(updated);
    widget.onCompleted();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EpilogueTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: EpilogueTheme.starGold),
                  const SizedBox(width: 10),
                  Text(
                    'STAR STREAM SETUP',
                    style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                  const Spacer(),
                  Text(
                    'Step ${_currentPage + 1} / 4',
                    style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildPermissionsStep(),
                  _buildUserTypeStep(),
                  _buildStartingKitStep(),
                  _buildTourStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                      child: Text('Back', style: TextStyle(color: EpilogueTheme.textMuted)),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EpilogueTheme.starGold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: _nextPage,
                    child: Text(_currentPage == 3 ? 'Enter the Star Stream' : 'Continue'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('1. Grant Permissions', style: TextStyle(color: EpilogueTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            'Epilogue needs storage access to scan your EPUB library, save reading progress, and import/export backups.',
            style: TextStyle(color: EpilogueTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _storageGranted ? Colors.green.withValues(alpha: 0.2) : EpilogueTheme.surface,
              foregroundColor: _storageGranted ? Colors.greenAccent : EpilogueTheme.starGold,
            ),
            onPressed: _requestPermissions,
            icon: Icon(_storageGranted ? Icons.check_circle : Icons.folder_open),
            label: Text(_storageGranted ? 'Storage Permission Granted' : 'Grant Storage Permission'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('2. New or Existing User?', style: TextStyle(color: EpilogueTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          RadioListTile<bool>(
            value: false,
            groupValue: _isExistingUser,
            activeColor: EpilogueTheme.starGold,
            title: Text('I am a New User', style: TextStyle(color: EpilogueTheme.textPrimary)),
            subtitle: Text('Guide me through setting up my Incarnation and Library.', style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 12)),
            onChanged: (v) => setState(() => _isExistingUser = v ?? false),
          ),
          RadioListTile<bool>(
            value: true,
            groupValue: _isExistingUser,
            activeColor: EpilogueTheme.starGold,
            title: Text('I am an Existing User (Migrate / Backup)', style: TextStyle(color: EpilogueTheme.textPrimary)),
            subtitle: Text('Follow the steps below so all your books and progress are backed up.', style: TextStyle(color: EpilogueTheme.textMuted, fontSize: 12)),
            onChanged: (v) => setState(() => _isExistingUser = v ?? true),
          ),
          if (_isExistingUser) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: EpilogueTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: EpilogueTheme.starGold.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Backup & Migration Steps:', style: TextStyle(color: EpilogueTheme.starGold, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('1. Select a dedicated folder for your EPUBs.', style: TextStyle(color: EpilogueTheme.textSecondary, fontSize: 13)),
                  Text('2. Move all your books into that folder.', style: TextStyle(color: EpilogueTheme.textSecondary, fontSize: 13)),
                  Text('3. Re-open Epilogue and go to Settings → Import Backup to restore everything.', style: TextStyle(color: EpilogueTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStartingKitStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('3. Starting Incarnation Setup', style: TextStyle(color: EpilogueTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            style: TextStyle(color: EpilogueTheme.textPrimary),
            decoration: InputDecoration(
              labelText: 'Incarnation Name',
              labelStyle: TextStyle(color: EpilogueTheme.textMuted),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: EpilogueTheme.border)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: EpilogueTheme.starGold)),
            ),
          ),
          const SizedBox(height: 16),
          Text('Starting Sponsor (or Independent)', style: TextStyle(color: EpilogueTheme.starGold, fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(
            value: _selectedSponsor,
            dropdownColor: EpilogueTheme.surface,
            style: TextStyle(color: EpilogueTheme.textPrimary),
            items: [
              const DropdownMenuItem(value: '', child: Text('Independent (No Sponsor — allows Modifiers)')),
              ...OrvService.allSponsorsWithTiers.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))),
            ],
            onChanged: (v) => setState(() => _selectedSponsor = v ?? ''),
          ),
          const SizedBox(height: 16),
          Text('Starting Attribute', style: TextStyle(color: EpilogueTheme.starGold, fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(
            value: _selectedAttribute,
            dropdownColor: EpilogueTheme.surface,
            style: TextStyle(color: EpilogueTheme.textPrimary),
            items: const [
              DropdownMenuItem(value: 'Reader', child: Text('Reader')),
              DropdownMenuItem(value: 'Writer', child: Text('Writer')),
              DropdownMenuItem(value: 'Pro Gamer', child: Text('Pro Gamer')),
              DropdownMenuItem(value: 'Lone Wolf', child: Text('Lone Wolf')),
            ],
            onChanged: (v) => setState(() => _selectedAttribute = v ?? 'Reader'),
          ),
          const SizedBox(height: 16),
          Text('Starting Skill', style: TextStyle(color: EpilogueTheme.starGold, fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(
            value: _selectedSkill,
            dropdownColor: EpilogueTheme.surface,
            style: TextStyle(color: EpilogueTheme.textPrimary),
            items: OrvService.allSkillsWithTiers
                .take(5)
                .map((s) => DropdownMenuItem(value: s.name, child: Text(s.name)))
                .toList(),
            onChanged: (v) => setState(() => _selectedSkill = v ?? 'Weapons Training'),
          ),
        ],
      ),
    );
  }

  Widget _buildTourStep() {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('4. Quick App Tour', style: TextStyle(color: EpilogueTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          ListTile(
            leading: Icon(Icons.menu_book, color: EpilogueTheme.starGold),
            title: Text('Library', style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text('Import and read your EPUBs with customizable themes.', style: TextStyle(color: EpilogueTheme.textMuted)),
          ),
          ListTile(
            leading: Icon(Icons.auto_awesome, color: EpilogueTheme.starGold),
            title: Text('Scenarios', style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text('Clear Main, Sub, and Hidden Scenarios as you read to earn coins and Fables.', style: TextStyle(color: EpilogueTheme.textMuted)),
          ),
          ListTile(
            leading: Icon(Icons.collections_bookmark, color: EpilogueTheme.starGold),
            title: Text('Archives & Notes', style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text('Review your highlights and bookmarks in one dedicated tab.', style: TextStyle(color: EpilogueTheme.textMuted)),
          ),
          ListTile(
            leading: Icon(Icons.person_outline, color: EpilogueTheme.starGold),
            title: Text('Attribute Window', style: TextStyle(color: EpilogueTheme.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text('View your Star Stream status, equip Skills/Stigmas/Fables, and read your Overall Evaluation.', style: TextStyle(color: EpilogueTheme.textMuted)),
          ),
        ],
      ),
    );
  }
}
