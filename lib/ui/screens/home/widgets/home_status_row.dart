import 'package:eClassify/new_development/status/widgets/home_status_strip.dart';
import 'package:eClassify/ui/screens/home/widgets/home_add_listing_button.dart';
import 'package:flutter/material.dart';

/// Home header row: tricolor Add Listing (left) + status strip (right).
/// Left-scrolling the profile/status strip hides the Add Listing button.
class HomeStatusRow extends StatefulWidget {
  const HomeStatusRow({super.key});

  @override
  State<HomeStatusRow> createState() => _HomeStatusRowState();
}

class _HomeStatusRowState extends State<HomeStatusRow> {
  static const _hideOffset = 12.0;

  final ScrollController _statusScrollController = ScrollController();
  bool _hideAddListing = false;

  @override
  void initState() {
    super.initState();
    _statusScrollController.addListener(_onStatusScroll);
  }

  @override
  void dispose() {
    _statusScrollController
      ..removeListener(_onStatusScroll)
      ..dispose();
    super.dispose();
  }

  void _onStatusScroll() {
    if (!_statusScrollController.hasClients) return;
    final hide = _statusScrollController.offset > _hideOffset;
    if (hide == _hideAddListing) return;
    setState(() => _hideAddListing = hide);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8, top: 0, bottom: 0),
      child: SizedBox(
        height: 110,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                alignment: AlignmentDirectional.centerStart,
                widthFactor: _hideAddListing ? 0 : 1,
                child: const HomeAddListingButton(),
              ),
            ),
            Expanded(
              child: HomeStatusStrip(controller: _statusScrollController),
            ),
          ],
        ),
      ),
    );
  }
}
