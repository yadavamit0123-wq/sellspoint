import 'package:eClassify/ui/theme/theme.dart';
import 'package:eClassify/ui/theme/theme_colors.dart';
import 'package:eClassify/utils/debounce_mixin.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/voice_search.dart';
import 'package:flutter/material.dart';
import 'package:eClassify/utils/app_icons.dart';

enum ItemDisplayType { list, grid }

class ItemSearchBar extends StatefulWidget implements PreferredSizeWidget {
  const ItemSearchBar({
    required this.onSearch,
    required this.displayType,
    this.autoStartVoice = false,
    super.key,
  });

  final ValueChanged<String?> onSearch;
  final ValueNotifier<ItemDisplayType> displayType;
  final bool autoStartVoice;

  @override
  State<ItemSearchBar> createState() => _ItemSearchBarState();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _ItemSearchBarState extends State<ItemSearchBar>
    with DebounceMixin<ItemSearchBar, String?> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode(canRequestFocus: true);
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoStartVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startVoiceSearch();
      });
    }
  }

  @override
  void dispose() {
    VoiceSearch.stop();
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _startVoiceSearch() async {
    if (_listening) return;
    setState(() => _listening = true);
    final spoken = await VoiceSearch.listen(
      context,
      onPartial: (text) {
        if (!mounted) return;
        _searchController.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
    );
    if (!mounted) return;
    setState(() => _listening = false);
    if (spoken == null || spoken.isEmpty) return;

    _searchController.value = TextEditingValue(
      text: spoken,
      selection: TextSelection.collapsed(offset: spoken.length),
    );
    // Same path as typed search: existing onSearch -> get-item API.
    widget.onSearch(spoken);
  }

  @override
  void onDebounced(String? value) {
    if (value == null || value.isEmpty) {
      widget.onSearch(null);
    } else {
      widget.onSearch(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        spacing: 5,
        children: [
          Expanded(
            child: TextField(
              focusNode: _focusNode,
              autofocus: false,
              controller: _searchController,
              onChanged: debounce,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: context.color.territoryColor),
                ),
                hintText: 'searchHintLbl'.translate(context),
                hintStyle: TextStyle(color: context.color.textLightColor),
                prefixIcon: Icon(
                  AppIcons.magnifyingGlass,
                  color: context.color.territoryColor,
                ),
                prefixIconConstraints: BoxConstraints.tight(Size.square(38)),
                suffixIcon: IconButton(
                  tooltip: 'voiceSearch'.translate(context),
                  onPressed: _listening ? null : _startVoiceSearch,
                  icon: Icon(
                    AppIcons.microphoneFill,
                    color: _listening
                        ? context.color.territoryColor
                        : context.color.textLightColor,
                  ),
                ),
                constraints: BoxConstraints(maxHeight: 48),
              ),
              onTapOutside: (_) {
                _focusNode.unfocus();
              },
            ),
          ),
          IconButton(
            style: IconButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              fixedSize: Size.square(48),
            ),
            onPressed: () => widget.displayType.value = ItemDisplayType.list,
            icon: ValueListenableBuilder(
              valueListenable: widget.displayType,
              builder: (context, value, child) {
                final icon = value == ItemDisplayType.list
                    ? AppIcons.squareSplitVerticalFill
                    : AppIcons.squareSplitVertical;
                return Icon(icon, color: context.colorScheme.onSurface);
              },
            ),
          ),
          IconButton(
            style: IconButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              fixedSize: Size.square(48),
            ),
            onPressed: () => widget.displayType.value = ItemDisplayType.grid,
            icon: ValueListenableBuilder(
              valueListenable: widget.displayType,
              builder: (context, value, child) {
                final icon = value == ItemDisplayType.grid
                    ? AppIcons.gridFourFill
                    : AppIcons.gridFour;
                return Icon(icon, color: context.colorScheme.onSurface);
              },
            ),
          ),
        ],
      ),
    );
  }
}
