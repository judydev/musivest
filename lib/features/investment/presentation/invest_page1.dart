import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/investment/presentation/track_artwork.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';

class InvestPage1 extends StatefulWidget {
  const InvestPage1({
    super.key,
    this.trackId = '',
    this.artistId = '',
    this.artistName = '',
    this.trackName = '',
    this.artistImageUrl,
    this.artworkUrl,
  });

  final String trackId;
  final String artistId;
  final String artistName;
  final String trackName;
  final String? artistImageUrl;
  final String? artworkUrl;

  @override
  State<InvestPage1> createState() => _InvestPage1State();
}

class _InvestPage1State extends State<InvestPage1> {
  int _selectedIndex = 0; // 0 = Buy, 1 = Sell

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          ListTile(
            leading: ProfileAvatar(
              size: AvatarSize.small,
              imageUrl: widget.artistImageUrl,
            ),
            title: Text(widget.artistName.isNotEmpty ? widget.artistName : 'Artist Name'),
            subtitle: Text(widget.trackName.isNotEmpty ? widget.trackName : 'Track Name'),
            // trailing: IconButton(
            //   onPressed: () {},
            //   icon: const Icon(Icons.more_horiz),
            // ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                TrackArtwork(
                  imageUrl: widget.artworkUrl,
                  size: TrackArtworkSize.large,
                  orientation: TrackArtworkOrientation.landscape,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: SizedBox(
                    height: 120,
                    child: LineChart(points: generatePoints()),
                  ),
                ),
              ],
            ),
          ),
          // Buy/Sell
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: _TabStyleButton(
                    label: 'Buy',
                    selected: _selectedIndex == 0,
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                ),
                Expanded(
                  child: _TabStyleButton(
                    label: 'Sell',
                    selected: _selectedIndex == 1,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _OrderForm(
              modeLabel: _selectedIndex == 0 ? 'Buy' : 'Sell',
            ),
          ),
        ],
      ),
    );
  }
}

/// A full-width button styled like a tab (filled when selected, outline when not).
class _TabStyleButton extends StatelessWidget {
  const _TabStyleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              color: selected
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderForm extends StatelessWidget {
  const _OrderForm({required this.modeLabel});

  final String modeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Money box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    prefixText: '\$',
                    hintText: '0.00',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Available cash field
          Text(
            'Available cash: \$10.00',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 0, 30, 230),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                // TODO: handle confirm
              },
              child: const Text('Confirm'),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}