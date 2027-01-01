import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/gtd_workflow/gtd_workflow.dart';
import 'package:sptm_client/application/mission_management/mission_management.dart';
import 'package:sptm_client/application/prioritization/prioritization.dart';
import 'package:sptm_client/application/progress_tracking/progress_tracking.dart';
import 'package:sptm_client/application/task_management/task_management.dart';
import 'package:sptm_client/presentation/tasks/time_spent_section.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// The target of a task. A single choice between all targets makes it
/// impossible to select two of them.
typedef _Link = ({String? missionStatementId, String? focusAreaId});

typedef _TaskFormData = ({
  MissionStatement? statement,
  List<FocusArea> focusAreas,
  Task? task,
  List<Subtask> subtasks,
  List<ChecklistItem> checklistItems,
  double checklistCompletion,
  List<Context> contexts,
});

/// Creates a task, converts an InboxItem to one (UC-4) or edits an existing one
/// (UC-2), and then suggests a quadrant for it (UC-3).
class TaskFormView extends StatefulWidget {
  const TaskFormView({
    super.key,
    required this.missionManager,
    required this.taskManager,
    required this.prioritizationService,
    required this.gtdService,
    required this.progressService,
    required this.onOpenMission,
    this.taskId,
    this.inboxItem,
  }) : assert(taskId == null || inboxItem == null);

  final MissionManager missionManager;
  final TaskManager taskManager;
  final PrioritizationService prioritizationService;
  final GTDService gtdService;
  final ProgressService progressService;
  final VoidCallback onOpenMission;

  /// Null to create a new task.
  final String? taskId;

  /// The item that the new task is created from, if any.
  final InboxItem? inboxItem;

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends LoadedState<TaskFormView, _TaskFormData> {
  late final _title = TextEditingController(text: widget.inboxItem?.text);
  final _description = TextEditingController();
  final _location = TextEditingController();
  var _priority = Priority.medium;
  var _isNextAction = false;
  final _contextIds = <String>{};
  _Link? _link;

  /// In local time.
  DateTime? _dueDate;

  /// The task as it was when the form was opened.
  Task? _original;
  var _originalContextIds = const <String>{};
  var _isInitialized = false;
  var _isSaving = false;
  var _invalidFields = <String>{};

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Future<_TaskFormData> load() async {
    final missionManager = widget.missionManager;
    final taskManager = widget.taskManager;
    final taskId = widget.taskId;
    final statement = await missionManager.getCurrentMissionStatement();
    final focusAreas = sortFocusAreas(await missionManager.getFocusAreas());
    final contexts = await widget.gtdService.getContexts();
    if (taskId == null) {
      return (
        statement: statement,
        focusAreas: focusAreas,
        task: null,
        subtasks: const <Subtask>[],
        checklistItems: const <ChecklistItem>[],
        checklistCompletion: 0.0,
        contexts: contexts,
      );
    }
    final task = await taskManager.getTaskById(taskId);
    if (task == null) {
      throw TaskNotFoundException(taskId);
    }
    final subtasks = await taskManager.getSubtasks(taskId);
    final checklistItems = await taskManager.getChecklistItems(taskId);
    final checklistCompletion = await widget.progressService
        .getChecklistCompletion(taskId);
    final assigned = await widget.gtdService.getContextsForTask(taskId);
    // Later loads must not overwrite what the user is typing.
    if (mounted && !_isInitialized) {
      _isInitialized = true;
      _initialize(task, focusAreas);
      _originalContextIds = {for (final item in assigned) item.id};
      _contextIds.addAll(_originalContextIds);
    }
    return (
      statement: statement,
      focusAreas: focusAreas,
      task: task,
      subtasks: subtasks,
      checklistItems: checklistItems,
      checklistCompletion: checklistCompletion,
      contexts: contexts,
    );
  }

  void _initialize(Task task, List<FocusArea> focusAreas) {
    _original = task;
    _title.text = task.title;
    _description.text = task.description;
    _location.text = task.location ?? '';
    _priority = task.priority;
    _isNextAction = task.nextAction;
    _dueDate = task.dueDate?.toLocal();
    final isRemovedArea =
        task.focusAreaId != null &&
        !focusAreas.any((area) => area.id == task.focusAreaId);
    _link = isRemovedArea
        ? null
        : (
            missionStatementId: task.missionStatementId,
            focusAreaId: task.focusAreaId,
          );
  }

  Future<void> _save() async {
    final original = _original;
    final location = _location.text.trim();
    final data = TaskData(
      title: _title.text,
      description: _description.text,
      dueDate: _dueDate,
      location: location.isEmpty ? null : location,
      priority: _priority,
      missionStatementId: _link?.missionStatementId,
      focusAreaId: _link?.focusAreaId,
      sourceAppointmentRef: original?.sourceAppointmentRef,
    );
    setState(() => _isSaving = true);
    await runAction(context, () async {
      try {
        final saved = await _store(data);
        if (!mounted) {
          return;
        }
        if (original == null ||
            original.dueDate != saved.dueDate ||
            original.priority != saved.priority) {
          await classifyTask(context, widget.prioritizationService, saved);
        }
        if (mounted) {
          Navigator.of(context).pop();
        }
      } on TaskValidationException catch (error) {
        if (mounted) {
          setState(() => _invalidFields = error.missingOrInvalidFields);
        }
      }
    });
    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  Future<Task> _store(TaskData data) async {
    final gtdService = widget.gtdService;
    final item = widget.inboxItem;
    if (item != null) {
      return gtdService.convertToTask(
        item.id,
        data,
        contextIds: _contextIds.toList(),
        markAsNextAction: _isNextAction,
      );
    }
    final original = _original;
    final saved = original == null
        ? await widget.taskManager.createTask(data)
        : await widget.taskManager.updateTask(original.id, data);
    // If a step below fails, saving again must not create a second task.
    _original = saved;
    for (final id in _contextIds.difference(_originalContextIds)) {
      await gtdService.assignContext(saved.id, id);
    }
    for (final id in _originalContextIds.difference(_contextIds)) {
      await gtdService.removeContext(saved.id, id);
    }
    return saved.nextAction == _isNextAction
        ? saved
        : gtdService.markNextAction(saved.id, nextAction: _isNextAction);
  }

  Future<void> _pickDate() async {
    final current = _dueDate;
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(
        () => _dueDate = DateTime(
          date.year,
          date.month,
          date.day,
          // Without a time, a task is due at the end of the day.
          current?.hour ?? 23,
          current?.minute ?? 59,
        ),
      );
    }
  }

  Future<void> _pickTime(DateTime current) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time != null && mounted) {
      setState(
        () => _dueDate = DateTime(
          current.year,
          current.month,
          current.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  /// Runs [change] on a subtask or checklist item, which is stored at once.
  Future<void> _change(Future<void> Function() change) =>
      runAction(context, () async {
        await change();
        await reload();
      });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.taskId != null
            ? 'Task Details'
            : widget.inboxItem != null
            ? 'New Task from Inbox'
            : 'New Task',
      ),
    ),
    body: SafeArea(child: super.build(context)),
  );

  @override
  Widget buildLoaded(BuildContext context, _TaskFormData data) {
    final task = data.task;
    final isEditable = task == null || !task.archived;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              MissionBanner(
                statement: data.statement,
                onOpenMission: widget.onOpenMission,
                compact: true,
              ),
              if (!isEditable)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.archive_outlined),
                    title: Text('This task is archived and read-only.'),
                  ),
                ),
              ..._buildFields(data, isEditable: isEditable),
              _buildGtd(data.contexts, isEditable: isEditable),
              if (isEditable)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: const Text('Save Task'),
                  ),
                ),
              if (task == null)
                const Text(
                  'You can add subtasks, a checklist and the time spent after '
                  'saving the task.',
                )
              else ...[
                _buildSubtasks(task, data.subtasks),
                _buildChecklist(
                  task,
                  data.checklistItems,
                  data.checklistCompletion,
                ),
                TimeSpentSection(
                  progressService: widget.progressService,
                  taskId: task.id,
                  isEditable: !task.archived,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields(_TaskFormData data, {required bool isEditable}) {
    final statement = data.statement;
    final task = data.task;
    final dueDate = _dueDate;
    final isLinkInvalid =
        _invalidFields.contains('missionStatementId') ||
        _invalidFields.contains('focusAreaId');
    final wasFocusAreaRemoved =
        task != null && !data.focusAreas.any((a) => a.id == task.focusAreaId)
        ? task.focusAreaId != null
        : false;
    return [
      TextField(
        controller: _title,
        enabled: isEditable,
        decoration: InputDecoration(
          labelText: 'Title',
          errorText: _invalidFields.contains('title') ? 'Enter a title.' : null,
        ),
        onChanged: (_) => setState(() => _invalidFields.remove('title')),
      ),
      TextField(
        controller: _description,
        enabled: isEditable,
        decoration: const InputDecoration(
          labelText: 'Description',
          alignLabelWithHint: true,
        ),
        minLines: 2,
        maxLines: 8,
      ),
      DropdownButtonFormField<_Link>(
        initialValue: _link,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Linked to',
          helperText: wasFocusAreaRemoved
              ? 'The Focus Area of this task has been removed.'
              : null,
          errorText: isLinkInvalid
              ? 'Choose the Mission Statement or a Focus Area.'
              : null,
        ),
        hint: const Text('What does this task serve?'),
        items: [
          if (statement != null)
            DropdownMenuItem(
              value: (missionStatementId: statement.id, focusAreaId: null),
              child: const Text('Mission Statement'),
            ),
          for (final area in data.focusAreas)
            DropdownMenuItem(
              value: (missionStatementId: null, focusAreaId: area.id),
              child: Text(
                'Focus Area: ${area.name}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: isEditable
            ? (link) => setState(() {
                _link = link;
                _invalidFields.removeAll(['missionStatementId', 'focusAreaId']);
              })
            : null,
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text('Priority'),
          SegmentedButton<Priority>(
            segments: [
              for (final priority in Priority.values)
                ButtonSegment(value: priority, label: Text(priority.label)),
            ],
            selected: {_priority},
            onSelectionChanged: isEditable
                ? (selection) => setState(() => _priority = selection.single)
                : null,
          ),
        ],
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: isEditable ? _pickDate : null,
            icon: const Icon(Icons.event),
            label: Text(
              dueDate == null
                  ? 'Set due date'
                  : 'Due ${formatDateTime(dueDate)}',
            ),
          ),
          if (isEditable && dueDate != null) ...[
            IconButton(
              onPressed: () => _pickTime(dueDate),
              tooltip: 'Change due time',
              icon: const Icon(Icons.schedule),
            ),
            IconButton(
              onPressed: () => setState(() => _dueDate = null),
              tooltip: 'Clear due date',
              icon: const Icon(Icons.clear),
            ),
          ],
        ],
      ),
      TextField(
        controller: _location,
        enabled: isEditable,
        decoration: const InputDecoration(labelText: 'Location'),
      ),
    ];
  }

  Widget _buildGtd(List<Context> contexts, {required bool isEditable}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          SwitchListTile(
            value: _isNextAction,
            onChanged: isEditable
                ? (value) => setState(() => _isNextAction = value)
                : null,
            title: const Text('Next Action'),
            subtitle: const Text('Can be worked on next'),
            contentPadding: EdgeInsets.zero,
          ),
          const Text('Contexts'),
          if (contexts.isEmpty)
            const Text('No Contexts yet, such as @home or @phone.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in contexts)
                  FilterChip(
                    label: Text(item.name),
                    selected: _contextIds.contains(item.id),
                    onSelected: isEditable
                        ? (selected) => setState(
                            () => selected
                                ? _contextIds.add(item.id)
                                : _contextIds.remove(item.id),
                          )
                        : null,
                  ),
              ],
            ),
          if (isEditable)
            AddItemField(
              label: 'New Context',
              buttonLabel: 'Add Context',
              onAdd: (name) async {
                final created = await widget.gtdService.createContext(name);
                _contextIds.add(created.id);
                await reload();
              },
            ),
        ],
      );

  Widget _buildSubtasks(Task task, List<Subtask> subtasks) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      const SectionTitle('Subtasks'),
      if (subtasks.isEmpty) const Text('No subtasks.'),
      for (final subtask in subtasks)
        Row(
          spacing: 12,
          children: [
            Expanded(child: Text(subtask.title)),
            Semantics(
              label: 'Status of ${subtask.title}',
              child: DropdownButton<TaskStatus>(
                value: subtask.status,
                items: [
                  for (final status in TaskStatus.values)
                    DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: task.archived
                    ? null
                    : (status) => _change(
                        () => widget.taskManager.updateSubtaskStatus(
                          subtask.id,
                          status!,
                        ),
                      ),
              ),
            ),
          ],
        ),
      if (!task.archived)
        AddItemField(
          label: 'New subtask',
          buttonLabel: 'Add Subtask',
          onAdd: (title) async {
            await widget.taskManager.addSubtask(task.id, title);
            await reload();
          },
        ),
    ],
  );

  Widget _buildChecklist(
    Task task,
    List<ChecklistItem> items,
    double completion,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      const SectionTitle('Checklist'),
      Checklist(
        items: items,
        completion: completion,
        onToggle: task.archived
            ? null
            : (item) => _change(
                () => widget.taskManager.toggleChecklistItem(item.id),
              ),
      ),
      if (!task.archived)
        AddItemField(
          label: 'New checklist item',
          buttonLabel: 'Add Item',
          onAdd: (text) async {
            await widget.taskManager.addChecklistItem(task.id, text);
            await reload();
          },
        ),
    ],
  );
}
