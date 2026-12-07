import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum EmojiPickerKind { product, store }

class EmojiPickerField extends StatelessWidget {
  final String? value;
  final String defaultEmoji;
  final EmojiPickerKind kind;
  final ValueChanged<String?> onChanged;

  const EmojiPickerField({
    super.key,
    required this.value,
    required this.defaultEmoji,
    required this.kind,
    required this.onChanged,
  });

  static const _productEmojis = [
    '🥛',
    '🥚',
    '🍞',
    '🍚',
    '🥩',
    '🍗',
    '🐟',
    '🥬',
    '🍎',
    '🍌',
    '☕',
    '🧃',
    '🍜',
    '🥫',
    '🧂',
    '🧴',
    '🧼',
    '🧻',
    '🧹',
    '💊',
  ];
  static const _storeEmojis = [
    '🏪',
    '🛒',
    '🏬',
    '🧺',
    '🥖',
    '🥩',
    '💊',
    '🛍️',
    '📦',
    '🏷️',
    '🏢',
    '📍',
  ];

  @override
  Widget build(BuildContext context) {
    final selectedEmoji = _normalized(value) ?? defaultEmoji;
    return Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFFE8F6EB),
          child: Text(selectedEmoji, style: const TextStyle(fontSize: 24)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextButton.icon(
            onPressed: () => _openPicker(context),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text(
              'Change icon',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: TextButton.styleFrom(foregroundColor: Color(0xFF38A653)),
          ),
        ),
      ],
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => _EmojiPickerSheet(
        emojis: kind == EmojiPickerKind.product ? _productEmojis : _storeEmojis,
        currentValue: value,
        defaultEmoji: defaultEmoji,
      ),
    );
    if (selected == null) return;
    onChanged(selected.isEmpty ? null : selected);
  }

  String? _normalized(String? emoji) {
    final trimmed = emoji?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class _EmojiPickerSheet extends StatefulWidget {
  final List<String> emojis;
  final String? currentValue;
  final String defaultEmoji;

  const _EmojiPickerSheet({
    required this.emojis,
    required this.currentValue,
    required this.defaultEmoji,
  });

  @override
  State<_EmojiPickerSheet> createState() => _EmojiPickerSheetState();
}

class _EmojiPickerSheetState extends State<_EmojiPickerSheet> {
  late final TextEditingController _customEmojiController;

  @override
  void initState() {
    super.initState();
    final current = widget.currentValue?.trim() ?? '';
    _customEmojiController = TextEditingController(
      text: widget.emojis.contains(current) ? '' : current,
    );
  }

  @override
  void dispose() {
    _customEmojiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose an icon', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: widget.emojis.length,
            itemBuilder: (context, index) {
              final emoji = widget.emojis[index];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.pop(context, emoji),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _customEmojiController,
            inputFormatters: [_SingleGraphemeFormatter()],
            onChanged: (_) => setState(() {}),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
            decoration: const InputDecoration(
              labelText: 'Custom emoji',
              hintText: 'Type one emoji',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                borderSide: BorderSide.none,
              ),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context, ''),
                child: const Text('Reset to default'),
              ),
              FilledButton(
                onPressed: _customEmojiController.text.characters.isEmpty
                    ? null
                    : () => Navigator.pop(
                        context,
                        _customEmojiController.text.characters.first,
                      ),
                child: const Text('Use emoji'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _SingleGraphemeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final graphemes = newValue.text.characters;
    if (graphemes.length <= 1) return newValue;
    final first = graphemes.first;
    return TextEditingValue(
      text: first,
      selection: TextSelection.collapsed(offset: first.length),
    );
  }
}
