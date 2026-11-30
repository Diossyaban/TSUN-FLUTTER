import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/input_glass.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/activity_repository.dart';
import '../domain/activity.dart';

/// §4.10 — one form serving both create (G2) and edit.
class ActivityFormPage extends ConsumerStatefulWidget {
  const ActivityFormPage({super.key, this.id});

  final int? id;

  bool get isEdit => id != null;

  @override
  ConsumerState<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends ConsumerState<ActivityFormPage> {
  final _producer = TextEditingController();
  final _businessDevelopment = TextEditingController();
  final _clientName = TextEditingController();
  final _classOfBusiness = TextEditingController();
  final _placementHandler = TextEditingController();
  final _estimatedPremium = TextEditingController();
  final _percentBrokerage = TextEditingController();
  final _estimatedBrokerage = TextEditingController();
  final _existingInsurer = TextEditingController();
  final _existingBroker = TextEditingController();
  final _closingPossibility = TextEditingController();
  final _proposalStatus = TextEditingController();
  final _remark = TextEditingController();

  String _typeOfBusiness = '';
  String _currency = 'IDR';
  String _status = 'Open';
  DateTime? _effectiveDate;
  DateTime? _submitTsun;
  bool _loading = false;
  bool _saving = false;

  static const _businessTypes = ['Cross Selling', 'Direct', 'Bank', 'Agent'];
  static const _currencies = ['IDR', 'USD'];
  static const _statuses = ['Open', 'Bind', 'Loss'];

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final activity =
          await ref.read(activityRepositoryProvider).find(widget.id!);
      if (!mounted) return;
      _producer.text = activity.producer;
      _businessDevelopment.text = activity.businessDevelopment;
      _clientName.text = activity.clientProspectName;
      _classOfBusiness.text = activity.classOfBusiness;
      _placementHandler.text = activity.placementHandler;
      _estimatedPremium.text = _numberToText(activity.estimatedPremium);
      _percentBrokerage.text = _numberToText(activity.percentBrokerage);
      _estimatedBrokerage.text = _numberToText(activity.estimatedBrokerage);
      _existingInsurer.text = activity.existingInsurer;
      _existingBroker.text = activity.existingBroker;
      _closingPossibility.text = _numberToText(activity.closingPossibility);
      _proposalStatus.text = activity.proposalStatus;
      _remark.text = activity.remark;
      setState(() {
        _typeOfBusiness = _businessTypes.contains(activity.typeOfBusiness)
            ? activity.typeOfBusiness
            : '';
        _currency = _currencies.contains(activity.curr) ? activity.curr : 'IDR';
        _status = _statuses.contains(activity.status) ? activity.status : 'Open';
        _effectiveDate = activity.effectiveDate == null
            ? null
            : DateTime.tryParse(activity.effectiveDate!);
        _submitTsun = activity.submitTsun == null
            ? null
            : DateTime.tryParse(activity.submitTsun!);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      await showAppDialog(
        context,
        title: 'Gagal',
        message: 'Activity tidak ditemukan.',
        isError: true,
      );
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/marketing/activities');
      }
    }
  }

  static String _numberToText(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  @override
  void dispose() {
    for (final controller in [
      _producer,
      _businessDevelopment,
      _clientName,
      _classOfBusiness,
      _placementHandler,
      _estimatedPremium,
      _percentBrokerage,
      _estimatedBrokerage,
      _existingInsurer,
      _existingBroker,
      _closingPossibility,
      _proposalStatus,
      _remark,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _parse(TextEditingController controller) {
    final raw = controller.text.trim();
    if (raw.isEmpty) return null;
    var text = raw.replaceAll(RegExp(r'[^0-9.,\-]'), '');
    if (text.contains(',')) {
      // 1.250.000,5 -> 1250000.5
      text = text.replaceAll('.', '').replaceAll(',', '.');
    } else {
      // "12.5" is a decimal, "1.250"/"1.250.000" use dots as thousand groups.
      final parts = text.split('.');
      final looksGrouped = parts.length > 2 ||
          (parts.length == 2 && parts.last.length == 3 && parts.first.length <= 3);
      if (looksGrouped) text = text.replaceAll('.', '');
    }
    return double.tryParse(text);
  }

  Future<bool> _validate() async {
    final missing = <String>[];
    if (_producer.text.trim().isEmpty) missing.add('Producer');
    if (_businessDevelopment.text.trim().isEmpty) {
      missing.add('Business Development');
    }
    if (_clientName.text.trim().isEmpty) missing.add('Client / Prospect Name');
    if (missing.isEmpty) return true;
    await showAppDialog(
      context,
      title: 'Missing Information',
      message: '${missing.join(', ')} is required.',
      isError: true,
    );
    return false;
  }

  Activity _build() => Activity(
        id: widget.id,
        producer: _producer.text.trim(),
        businessDevelopment: _businessDevelopment.text.trim(),
        typeOfBusiness: _typeOfBusiness,
        clientProspectName: _clientName.text.trim(),
        classOfBusiness: _classOfBusiness.text.trim(),
        placementHandler: _placementHandler.text.trim(),
        effectiveDate: Formatters.apiDateOrNull(_effectiveDate),
        curr: _currency,
        estimatedPremium: _parse(_estimatedPremium),
        percentBrokerage: _parse(_percentBrokerage),
        estimatedBrokerage: _parse(_estimatedBrokerage),
        existingInsurer: _existingInsurer.text.trim(),
        existingBroker: _existingBroker.text.trim(),
        closingPossibility: _parse(_closingPossibility),
        submitTsun: Formatters.apiDateOrNull(_submitTsun),
        proposalStatus: _proposalStatus.text.trim(),
        status: _status,
        remark: _remark.text.trim(),
      );

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!await _validate() || !mounted) return;
    setState(() => _saving = true);
    final repository = ref.read(activityRepositoryProvider);
    try {
      if (widget.isEdit) {
        await repository.update(widget.id!, _build());
      } else {
        await repository.create(_build());
      }
      ref.invalidate(activitiesProvider);
      if (!mounted) return;
      showGlassSnack(
        context,
        widget.isEdit
            ? 'Activity updated successfully!'
            : 'Activity saved successfully!',
      );
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/marketing/activities');
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showAppDialog(
        context,
        title: 'Gagal',
        message: error.message,
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showAppDialog(
        context,
        title: 'Gagal',
        message: 'Activity gagal disimpan.',
        isError: true,
      );
    }
  }

  Future<void> _pickDate({required bool submitTsun}) async {
    final initial = (submitTsun ? _submitTsun : _effectiveDate) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (submitTsun) {
        _submitTsun = picked;
      } else {
        _effectiveDate = picked;
      }
    });
  }

  void _recalculateBrokerage() {
    final premium = _parse(_estimatedPremium);
    final percent = _parse(_percentBrokerage);
    if (premium == null || percent == null) return;
    _estimatedBrokerage.text =
        _numberToText(premium * percent / 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.plum),
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    MediaQuery.sizeOf(context).width >= 700
                        ? (MediaQuery.sizeOf(context).width - 1100) / 2
                        : 20,
                    20,
                    MediaQuery.sizeOf(context).width >= 700
                        ? (MediaQuery.sizeOf(context).width - 1100) / 2
                        : 20,
                    60,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TopBar(
                        isEdit: widget.isEdit,
                        onBack: () => context.canPop()
                            ? context.pop()
                            : context.go('/marketing/activities'),
                      ),
                      const SizedBox(height: 14),
                      GlassCard(
                        radius: 32,
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _SectionTitle('Business Information'),
                            _FieldGrid(
                              children: [
                                _LabeledField(
                                  label: 'Producer',
                                  required: true,
                                  child: InputGlass(
                                    controller: _producer,
                                    hint: 'Producer',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Business Development',
                                  required: true,
                                  child: InputGlass(
                                    controller: _businessDevelopment,
                                    hint: 'Business Development',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Type of Business',
                                  required: true,
                                  child: _DropdownField(
                                    value: _typeOfBusiness,
                                    hint: '-- Select Business Type --',
                                    items: _businessTypes,
                                    onChanged: (value) =>
                                        setState(() => _typeOfBusiness = value),
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Client / Prospect Name',
                                  required: true,
                                  child: InputGlass(
                                    controller: _clientName,
                                    hint: 'Client / Prospect Name',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Class of Business',
                                  child: InputGlass(
                                    controller: _classOfBusiness,
                                    hint: 'Class of Business',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Placement Handler',
                                  child: InputGlass(
                                    controller: _placementHandler,
                                    hint: 'Placement Handler',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Effective Date',
                                  child: _DateField(
                                    value: _effectiveDate,
                                    onTap: () => _pickDate(submitTsun: false),
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Currency',
                                  child: _DropdownField(
                                    value: _currency,
                                    hint: 'Currency',
                                    items: _currencies,
                                    onChanged: (value) =>
                                        setState(() => _currency = value),
                                  ),
                                ),
                              ],
                            ),
                            const _SectionTitle('Premium & Brokerage'),
                            _FieldGrid(
                              children: [
                                _LabeledField(
                                  label: 'Estimated Premium',
                                  child: InputGlass(
                                    controller: _estimatedPremium,
                                    hint: '0',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    onChanged: (_) => _recalculateBrokerage(),
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Brokerage (%)',
                                  child: InputGlass(
                                    controller: _percentBrokerage,
                                    hint: '0',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    onChanged: (_) => _recalculateBrokerage(),
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Estimated Brokerage',
                                  child: InputGlass(
                                    controller: _estimatedBrokerage,
                                    hint: '0',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Existing Insurer',
                                  child: InputGlass(
                                    controller: _existingInsurer,
                                    hint: 'Existing Insurer',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Existing Broker',
                                  child: InputGlass(
                                    controller: _existingBroker,
                                    hint: 'Existing Broker',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Closing Possibility (%)',
                                  child: InputGlass(
                                    controller: _closingPossibility,
                                    hint: '0',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const _SectionTitle('Proposal & Status'),
                            _FieldGrid(
                              children: [
                                _LabeledField(
                                  label: 'Submit TSun',
                                  child: _DateField(
                                    value: _submitTsun,
                                    onTap: () => _pickDate(submitTsun: true),
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Proposal Status',
                                  child: InputGlass(
                                    controller: _proposalStatus,
                                    hint: 'Proposal Status',
                                    height: 50,
                                    radius: 18,
                                    fill: AppColors.glassField,
                                  ),
                                ),
                                _LabeledField(
                                  label: 'Status',
                                  child: _DropdownField(
                                    value: _status,
                                    hint: 'Status',
                                    items: _statuses,
                                    onChanged: (value) =>
                                        setState(() => _status = value),
                                  ),
                                ),
                              ],
                            ),
                            _LabeledField(
                              label: 'Remark',
                              child: TextAreaGlass(
                                controller: _remark,
                                hint: 'Remark',
                                minHeight: 120,
                                maxLines: 5,
                              ),
                            ),
                            const SizedBox(height: 28),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final stacked = constraints.maxWidth < 520;
                                final save = PrimaryButton(
                                  label: widget.isEdit
                                      ? 'Update Activity'
                                      : 'Save Activity',
                                  height: 56,
                                  radius: 20,
                                  loading: _saving,
                                  onPressed: _save,
                                );
                                final cancel = SecondaryButton(
                                  label: 'Cancel',
                                  height: 56,
                                  radius: 20,
                                  onPressed: () => context.canPop()
                                      ? context.pop()
                                      : context.go('/marketing/activities'),
                                );
                                if (stacked) {
                                  return Column(
                                    children: [
                                      save,
                                      const SizedBox(height: 12),
                                      cancel,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Expanded(flex: 2, child: save),
                                    const SizedBox(width: 12),
                                    Expanded(child: cancel),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.isEdit, required this.onBack});

  final bool isEdit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.plum),
            tooltip: 'Back',
          ),
        ),
        Expanded(
          child: PageHeader(
            title: isEdit ? 'Edit Activity' : 'Add Activity',
            subtitle: isEdit
                ? 'Update Marketing Opportunity'
                : 'Create New Marketing Opportunity',
            icon: FontAwesomeIcons.chartLine,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Container(
        padding: const EdgeInsets.only(bottom: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.hairline)),
        ),
        child: Text(
          title,
          style: AppText.cardTitle.copyWith(fontSize: 17.6),
        ),
      ),
    );
  }
}

class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const gap = 14.0;
        final columns = width >= 560 ? 2 : 1;
        final itemWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: RichText(
            text: TextSpan(
              text: label,
              style: AppText.caption.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.plum,
              ),
              children: [
                if (required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: Color(0xFF9C3B3B)),
                  ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final String hint;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.glassField,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x1A2F2131)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value.isEmpty ? null : value,
          hint: Text(
            hint,
            style: AppText.body.copyWith(
              color: const Color(0xFF847E88),
              fontSize: 15,
            ),
          ),
          isExpanded: true,
          icon: const Icon(Icons.expand_more_rounded,
              color: AppColors.textSecondary),
          style: AppText.body.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(18),
          items: [
            for (final item in items)
              DropdownMenuItem<String>(value: item, child: Text(item)),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onTap});

  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.glassField,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x1A2F2131)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value == null ? 'yyyy-mm-dd' : Formatters.apiDate(value!),
                style: AppText.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: value == null
                      ? const Color(0xFF847E88)
                      : AppColors.plum,
                ),
              ),
            ),
            const Icon(Icons.calendar_today_rounded,
                size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
