import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ink = Color(0xFF101426);
const violet = Color(0xFF7567F8);
const cyan = Color(0xFF42D6C7);
const muted = Color(0xFF8991A8);

void main() => runApp(const KhojApp());

class KhojApp extends StatelessWidget {
  const KhojApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KHOJ AI STUDIO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          brightness: Brightness.dark,
          surface: const Color(0xFF191F35),
        ),
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A2036),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFF303852)),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class DocumentaryProject {
  final String id;
  final String title;
  final String duration;
  final String language;
  final String createdAt;

  DocumentaryProject({
    required this.id,
    required this.title,
    required this.duration,
    required this.language,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'duration': duration,
    'language': language, 'createdAt': createdAt,
  };

  factory DocumentaryProject.fromJson(Map<String, dynamic> j) =>
      DocumentaryProject(
        id: j['id'] ?? '',
        title: j['title'] ?? 'Untitled documentary',
        duration: j['duration'] ?? '10 minutes',
        language: j['language'] ?? 'Hindi + English',
        createdAt: j['createdAt'] ?? '',
      );
}

class ProjectStore {
  static const _key = 'khoj_projects_v1';

  static Future<List<DocumentaryProject>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => DocumentaryProject.fromJson(e))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<DocumentaryProject> projects) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key, jsonEncode(projects.map((p) => p.toJson()).toList()));
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  List<DocumentaryProject> projects = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final p = await ProjectStore.load();
    if (!mounted) return;
    setState(() { projects = p; loading = false; });
  }

  Future<void> addProject(DocumentaryProject project) async {
    final updated = [project, ...projects];
    await ProjectStore.save(updated);
    if (!mounted) return;
    setState(() => projects = updated);
  }

  Future<void> deleteProject(String id) async {
    final updated = projects.where((p) => p.id != id).toList();
    await ProjectStore.save(updated);
    if (!mounted) return;
    setState(() => projects = updated);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(projects: projects, loading: loading,
        onCreate: createProject, onOpenProjects: () => setState(() => tab = 1)),
      ProjectsPage(projects: projects, loading: loading,
        onDelete: deleteProject, onCreate: createProject),
      const SettingsPage(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: const Color(0xFF171D31),
        indicatorColor: violet.withOpacity(.22),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.folder_rounded), label: 'Projects'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Settings'),
        ],
      ),
    );
  }

  Future<void> createProject() async {
    final result = await showModalBottomSheet<DocumentaryProject>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171D31),
      builder: (_) => const CreateProjectSheet(),
    );
    if (result != null) {
      await addProject(result);
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProjectDetailPage(project: result),
      ));
    }
  }
}

class HomePage extends StatelessWidget {
  final List<DocumentaryProject> projects;
  final bool loading;
  final VoidCallback onCreate;
  final VoidCallback onOpenProjects;
  const HomePage({super.key, required this.projects, required this.loading,
    required this.onCreate, required this.onOpenProjects});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(children: [
          Container(
            height: 46, width: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(colors: [violet, cyan]),
            ),
            child: const Icon(Icons.travel_explore_rounded, color: Colors.white, size: 27),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('KHOJ AI STUDIO', style: TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 1.1, fontSize: 17)),
              Text('Your documentary workspace',
                style: TextStyle(color: muted, fontSize: 11)),
            ],
          )),
          const Icon(Icons.account_circle_outlined, color: muted, size: 28),
        ]),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF34316C), Color(0xFF1C2947), Color(0xFF153C4B)],
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.12),
                borderRadius: BorderRadius.circular(20)),
              child: const Text('CREATE • EXPLORE • TELL STORIES',
                style: TextStyle(fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 18),
            const Text('Turn your idea into\na documentary.',
              style: TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            const Text('Start with a title. Build your next great story.',
              style: TextStyle(color: Color(0xFFD1D5E7), fontSize: 13)),
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create documentary'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: ink,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            )),
          ]),
        ),
        const SizedBox(height: 27),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Your workspace', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextButton(onPressed: onOpenProjects, child: const Text('View all')),
        ]),
        Row(children: [
          Expanded(child: StatCard(value: '${projects.length}', label: 'Projects', icon: Icons.folder_open_rounded)),
          const SizedBox(width: 12),
          const Expanded(child: StatCard(value: '1080p', label: 'Export target', icon: Icons.high_quality_rounded)),
        ]),
        const SizedBox(height: 25),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Recent projects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (projects.isNotEmpty) Text('${projects.length} saved', style: const TextStyle(color: muted, fontSize: 11)),
        ]),
        const SizedBox(height: 10),
        if (loading)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
        else if (projects.isEmpty)
          const EmptyState()
        else
          ...projects.take(3).map((p) => ProjectTile(project: p, onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProjectDetailPage(project: p)));
          })),
        const SizedBox(height: 20),
        const Text('Made for curious minds.', textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 11)),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const StatCard({super.key, required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: const Color(0xFF191F35),
      borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF29314A))),
    child: Row(children: [
      Icon(icon, color: cyan, size: 22), const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: muted, fontSize: 10)),
      ]),
    ]),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: const Color(0xFF191F35),
      borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF29314A))),
    child: const Column(children: [
      Icon(Icons.auto_awesome_outlined, size: 34, color: violet),
      SizedBox(height: 8),
      Text('Your first story starts here', style: TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(height: 4),
      Text('Create a project to see it in your workspace.',
        textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
    ]),
  );
}

class ProjectsPage extends StatelessWidget {
  final List<DocumentaryProject> projects;
  final bool loading;
  final Future<void> Function(String) onDelete;
  final VoidCallback onCreate;
  const ProjectsPage({super.key, required this.projects, required this.loading,
    required this.onDelete, required this.onCreate});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
    children: [
      const Text('My projects', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      const Text('Your documentary ideas, saved on this device.',
        style: TextStyle(color: muted, fontSize: 12)),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: onCreate, icon: const Icon(Icons.add),
        label: const Text('New project')),
      const SizedBox(height: 16),
      if (loading) const Center(child: CircularProgressIndicator())
      else if (projects.isEmpty) const EmptyState()
      else ...projects.map((p) => ProjectTile(project: p, onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ProjectDetailPage(project: p)));
      }, onDelete: () => onDelete(p.id))),
    ],
  );
}

class ProjectTile extends StatelessWidget {
  final DocumentaryProject project;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  const ProjectTile({super.key, required this.project, required this.onTap, this.onDelete});
  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFF191F35), elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFF29314A))),
    child: ListTile(
      onTap: onTap,
      leading: Container(width: 42, height: 42,
        decoration: BoxDecoration(color: violet.withOpacity(.16), borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.movie_creation_outlined, color: violet)),
      title: Text(project.title, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      subtitle: Text('${project.duration} • ${project.language}',
        style: const TextStyle(color: muted, fontSize: 10)),
      trailing: onDelete == null ? const Icon(Icons.chevron_right, color: muted)
        : IconButton(icon: const Icon(Icons.delete_outline, color: muted, size: 20),
          onPressed: () async {
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('Delete project?'),
              content: const Text('This removes the saved project from this device.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
              ],
            ));
            if (ok == true) onDelete?.call();
          }),
    ),
  );
}

class CreateProjectSheet extends StatefulWidget {
  const CreateProjectSheet({super.key});
  @override
  State<CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<CreateProjectSheet> {
  final titleController = TextEditingController();
  String duration = '10 minutes';
  String language = 'Hindi + English';
  String? error;

  @override
  void dispose() { titleController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, 22, 20, MediaQuery.of(context).viewInsets.bottom + 24),
    child: SingleChildScrollView(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 42, height: 4,
          decoration: BoxDecoration(color: muted.withOpacity(.5), borderRadius: BorderRadius.circular(5)))),
        const SizedBox(height: 20),
        const Text('Create documentary', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Start by giving your story a title.', style: TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 20),
        const FieldLabel('DOCUMENTARY TITLE'),
        TextField(controller: titleController, maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'e.g. The lost university of Nalanda')),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 4),
          child: Text(error!, style: const TextStyle(color: Colors.redAccent, fontSize: 11))),
        const SizedBox(height: 12),
        const FieldLabel('VIDEO DURATION'),
        Wrap(spacing: 8, runSpacing: 8, children: ['1 minute','5 minutes','10 minutes','15 minutes','20 minutes']
          .map((v) => ChoiceChip(label: Text(v), selected: duration == v,
            onSelected: (_) => setState(() => duration = v))).toList()),
        const SizedBox(height: 18),
        const FieldLabel('SCRIPT LANGUAGE'),
        Wrap(spacing: 8, children: ['Hindi + English','Hindi','English']
          .map((v) => ChoiceChip(label: Text(v), selected: language == v,
            onSelected: (_) => setState(() => language = v))).toList()),
        const SizedBox(height: 22),
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: () {
            final title = titleController.text.trim();
            if (title.isEmpty) { setState(() => error = 'Please enter a documentary title.'); return; }
            final now = DateTime.now();
            Navigator.pop(context, DocumentaryProject(
              id: now.microsecondsSinceEpoch.toString(), title: title,
              duration: duration, language: language, createdAt: now.toIso8601String()));
          },
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('Save project'),
        )),
      ],
    )),
  );
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(color: muted, fontSize: 10,
      letterSpacing: 1.1, fontWeight: FontWeight.bold)),
  );
}

class ProjectDetailPage extends StatelessWidget {
  final DocumentaryProject project;
  const ProjectDetailPage({super.key, required this.project});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Project details'), backgroundColor: ink),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [Color(0xFF34316C), Color(0xFF1C2947)])),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.movie_filter_rounded, size: 34, color: cyan),
          const SizedBox(height: 18),
          Text(project.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${project.duration}  •  ${project.language}',
            style: const TextStyle(color: Color(0xFFD1D5E7), fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 22),
      const Text('Production workflow', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const WorkflowRow(number: '01', title: 'Research & script', detail: 'AI research and documentary narration', state: 'Coming next'),
      const WorkflowRow(number: '02', title: 'Scene planner', detail: 'Break the script into visual scenes', state: 'Coming next'),
      const WorkflowRow(number: '03', title: 'Voiceover', detail: 'Upload narration and sync timing', state: 'Coming next'),
      const WorkflowRow(number: '04', title: 'Video editor', detail: 'Arrange clips, subtitles and music', state: 'Coming next'),
      const SizedBox(height: 18),
      OutlinedButton.icon(
        onPressed: () => showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('AI generation is not connected yet'),
          content: const Text('This first MVP saves projects on your device. The next development stage will connect a secure AI backend for research, script generation and scene planning.'),
          actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it'))],
        )),
        icon: const Icon(Icons.auto_awesome), label: const Text('AI script generation — coming next'),
      ),
      const SizedBox(height: 10),
      const Text('Your project is saved locally on this device.',
        textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
    ]),
  );
}

class WorkflowRow extends StatelessWidget {
  final String number, title, detail, state;
  const WorkflowRow({super.key, required this.number, required this.title,
    required this.detail, required this.state});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFF191F35),
      borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF29314A))),
    child: Row(children: [
      Text(number, style: const TextStyle(color: cyan, fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(detail, style: const TextStyle(color: muted, fontSize: 10)),
      ])),
      const SizedBox(width: 5),
      Text(state, style: const TextStyle(color: muted, fontSize: 9)),
    ]),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
    children: [
      const Text('Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      const Text('KHOJ AI STUDIO • MVP 0.1.0', style: TextStyle(color: muted, fontSize: 11)),
      const SizedBox(height: 22),
      const SettingsTile(icon: Icons.language, title: 'Language', subtitle: 'Hindi + English'),
      const SettingsTile(icon: Icons.cloud_outlined, title: 'AI services', subtitle: 'Not connected yet'),
      const SettingsTile(icon: Icons.workspace_premium_outlined, title: 'Plans & credits', subtitle: 'Subscription setup comes later'),
      const SettingsTile(icon: Icons.ads_click_outlined, title: 'Advertisements', subtitle: 'AdMob integration comes later'),
      const SettingsTile(icon: Icons.privacy_tip_outlined, title: 'Privacy & data', subtitle: 'Projects currently stay on this device'),
      const SizedBox(height: 20),
      const Text('Development note', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 7),
      const Text('This is the first functional foundation. Cloud accounts, AI APIs, video rendering, payments and ads must be integrated and tested before public launch.',
        style: TextStyle(color: muted, fontSize: 12, height: 1.5)),
    ],
  );
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const SettingsTile({super.key, required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: const Color(0xFF191F35),
      borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF29314A))),
    child: ListTile(
      leading: Icon(icon, color: cyan), title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 10)),
      trailing: const Icon(Icons.chevron_right, color: muted, size: 18),
    ),
  );
}
