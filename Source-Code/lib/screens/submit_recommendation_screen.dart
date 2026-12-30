import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../state/mendora_controller.dart';

enum RecommendationSubmitMode { shop, guide }

class SubmitRecommendationScreen extends StatefulWidget {
  const SubmitRecommendationScreen({
    super.key,
    required this.controller,
    this.initialMode = RecommendationSubmitMode.shop,
  });

  final MendoraController controller;
  final RecommendationSubmitMode initialMode;

  @override
  State<SubmitRecommendationScreen> createState() =>
      _SubmitRecommendationScreenState();
}

class _SubmitRecommendationScreenState
    extends State<SubmitRecommendationScreen> {
  final _shopFormKey = GlobalKey<FormState>();
  final _guideFormKey = GlobalKey<FormState>();

  late RecommendationSubmitMode _mode;
  bool _isSubmitting = false;

  // Local shop fields
  final _shopNameController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _addressController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _phoneController = TextEditingController();
  final _hoursController = TextEditingController(text: 'Open until 7:00 PM');
  final _distanceController = TextEditingController(text: '2.0');
  final Set<String> _selectedShopCategories = {'mobile'};
  String _priceRange = '\$\$';
  double _rating = 5.0;
  bool _isOpenNow = true;

  // DIY guide fields
  final _guideTitleController = TextEditingController();
  final _guideSummaryController = TextEditingController();
  final _guideMinutesController = TextEditingController(text: '25');
  final _guideSavingsController = TextEditingController(text: '85');
  final _guideToolsController = TextEditingController();
  final _guideSafetyController = TextEditingController(
    text: 'Turn off power or disconnect supply before beginning.',
  );
  final List<TextEditingController> _stepControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  late String _selectedGuideTopicId;
  RepairDifficulty _difficulty = RepairDifficulty.easy;
  SafetyLevel _safetyLevel = SafetyLevel.caution;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _selectedGuideTopicId = widget.controller.topics.first.id;
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _specialtyController.dispose();
    _addressController.dispose();
    _neighborhoodController.dispose();
    _phoneController.dispose();
    _hoursController.dispose();
    _distanceController.dispose();
    _guideTitleController.dispose();
    _guideSummaryController.dispose();
    _guideMinutesController.dispose();
    _guideSavingsController.dispose();
    _guideToolsController.dispose();
    _guideSafetyController.dispose();
    for (final c in _stepControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submitShop() async {
    if (!(_shopFormKey.currentState?.validate() ?? false)) return;
    if (_selectedShopCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one repair category for the shop.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final savedToFirebase = await widget.controller.submitLocalRepairShop(
      name: _shopNameController.text,
      categoryIds: _selectedShopCategories.toList(),
      specialty: _specialtyController.text,
      address: _addressController.text,
      neighborhood: _neighborhoodController.text,
      phone: _phoneController.text,
      hours: _hoursController.text,
      rating: _rating,
      priceRange: _priceRange,
      distanceKm:
          (double.tryParse(_distanceController.text.trim()) ?? 2.0).clamp(
        0.1,
        100.0,
      ),
      isOpenNow: _isOpenNow,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          savedToFirebase
              ? 'Shop recommendation submitted to Cloud Firestore!'
              : 'Shop recommendation added locally (connect Firebase to sync to cloud).',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  void _submitGuide() {
    if (!(_guideFormKey.currentState?.validate() ?? false)) return;

    final steps = _stepControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one instruction step.')),
      );
      return;
    }

    final tools = _guideToolsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    widget.controller.submitRepairGuide(
      topicId: _selectedGuideTopicId,
      title: _guideTitleController.text,
      summary: _guideSummaryController.text,
      difficulty: _difficulty,
      safetyLevel: _safetyLevel,
      estimatedMinutes:
          (int.tryParse(_guideMinutesController.text.trim()) ?? 25).clamp(
        5,
        600,
      ),
      estimatedSavings:
          (double.tryParse(_guideSavingsController.text.trim()) ?? 0).clamp(
        0,
        9999,
      ),
      tools: tools,
      stepInstructions: steps,
      safetyNote: _guideSafetyController.text.trim().isEmpty
          ? 'Follow standard safety precautions before starting.'
          : _guideSafetyController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Repair guide recommendation published to Mendora!'),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Submit Recommendation')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mode toggle: Local Shop vs DIY Guide
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<RecommendationSubmitMode>(
                  segments: const [
                    ButtonSegment(
                      value: RecommendationSubmitMode.shop,
                      icon: Icon(Icons.storefront_outlined, size: 18),
                      label: Text('Local Shop'),
                    ),
                    ButtonSegment(
                      value: RecommendationSubmitMode.guide,
                      icon: Icon(Icons.menu_book_outlined, size: 18),
                      label: Text('DIY Guide'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    setState(() => _mode = selection.first);
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (_mode == RecommendationSubmitMode.shop)
                _buildShopForm(theme, colors)
              else
                _buildGuideForm(theme, colors),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopForm(ThemeData theme, ColorScheme colors) {
    return Form(
      key: _shopFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recommend a Trusted Shop',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Share a reliable repair shop with the Mendora community. Saved to Cloud Firestore when connected.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _shopNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Shop Name',
                      hintText: 'e.g., MetroPhone Repair Lab',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 3) {
                        return 'Enter a shop name (at least 3 characters).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Text('Categories', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final topic in widget.controller.topics)
                        FilterChip(
                          label: Text(topic.name),
                          selected: _selectedShopCategories.contains(topic.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedShopCategories.add(topic.id);
                              } else {
                                _selectedShopCategories.remove(topic.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _specialtyController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Specialty / Services',
                      hintText: 'Screen swaps, battery service, diagnostics',
                      prefixIcon: Icon(Icons.build_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 5) {
                        return 'Briefly describe what this shop fixes.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _addressController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Street Address',
                      hintText: '120 Main Street',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 4) {
                        return 'Enter a valid street address.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _neighborhoodController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Neighborhood',
                            hintText: 'Downtown',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _distanceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Distance (km)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            hintText: '+1 555 010 2020',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _priceRange,
                          decoration:
                              const InputDecoration(labelText: 'Price Tier'),
                          items: const [
                            DropdownMenuItem(value: '\$', child: Text('\$')),
                            DropdownMenuItem(
                              value: '\$\$',
                              child: Text('\$\$'),
                            ),
                            DropdownMenuItem(
                              value: '\$\$\$',
                              child: Text('\$\$\$'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _priceRange = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _hoursController,
                    decoration: const InputDecoration(
                      labelText: 'Hours',
                      prefixIcon: Icon(Icons.schedule_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Your Rating (${_rating.toStringAsFixed(0)}/5)',
                    style: theme.textTheme.labelMedium,
                  ),
                  Row(
                    children: [
                      for (var star = 1; star <= 5; star++)
                        IconButton(
                          onPressed: () =>
                              setState(() => _rating = star.toDouble()),
                          icon: Icon(
                            star <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: const Color(0xFFF59E0B),
                            size: 28,
                          ),
                        ),
                    ],
                  ),
                  SwitchListTile(
                    value: _isOpenNow,
                    onChanged: (value) => setState(() => _isOpenNow = value),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Currently open for business'),
                    dense: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _isSubmitting ? null : _submitShop,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: const Text('Submit Shop Recommendation'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildGuideForm(ThemeData theme, ColorScheme colors) {
    return Form(
      key: _guideFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share a DIY Repair Guide', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Publish a step-by-step fix so others can follow it from Home and Topics.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _guideTitleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Guide Title',
                      hintText: 'e.g., Replace Windshield Wiper Blades',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 5) {
                        return 'Enter a descriptive guide title.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedGuideTopicId,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final topic in widget.controller.topics)
                        DropdownMenuItem(
                          value: topic.id,
                          child: Text(topic.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedGuideTopicId = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _guideSummaryController,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Short Summary',
                      hintText: 'What problem does this guide solve?',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 10) {
                        return 'Enter a brief summary (10+ characters).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<RepairDifficulty>(
                          initialValue: _difficulty,
                          decoration:
                              const InputDecoration(labelText: 'Difficulty'),
                          items: [
                            for (final d in RepairDifficulty.values)
                              DropdownMenuItem(value: d, child: Text(d.label)),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _difficulty = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<SafetyLevel>(
                          initialValue: _safetyLevel,
                          decoration:
                              const InputDecoration(labelText: 'Safety'),
                          items: [
                            for (final s in SafetyLevel.values)
                              DropdownMenuItem(value: s, child: Text(s.label)),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _safetyLevel = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _guideMinutesController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Est. Minutes'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _guideSavingsController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Est. Saved (\$)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _guideToolsController,
                    decoration: const InputDecoration(
                      labelText: 'Tools (comma separated)',
                      hintText: 'Screwdriver, Gloves, Cloth',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _guideSafetyController,
                    decoration: const InputDecoration(
                      labelText: 'Safety Precaution',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Instruction Steps',
                        style: theme.textTheme.labelMedium,
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(
                            () => _stepControllers.add(TextEditingController()),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Add Step'),
                      ),
                    ],
                  ),
                  for (var i = 0; i < _stepControllers.length; i++) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _stepControllers[i],
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              labelText: 'Step ${i + 1}',
                              hintText: 'Describe this action clearly',
                            ),
                          ),
                        ),
                        if (_stepControllers.length > 1)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                final removed = _stepControllers.removeAt(i);
                                removed.dispose();
                              });
                            },
                            icon: Icon(
                              Icons.remove_circle_outline_rounded,
                              color: colors.error,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _submitGuide,
              icon: const Icon(Icons.publish_rounded),
              label: const Text('Publish Guide Recommendation'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
