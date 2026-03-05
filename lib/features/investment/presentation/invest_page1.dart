import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/investment/presentation/track_artwork.dart';
import 'package:musivest/features/investment/data/fakedata.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';

class InvestPage1 extends StatelessWidget {
  const InvestPage1({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(),
        body: Column(
          children: [
            ListTile(
              leading: ProfileAvatar(size: AvatarSize.small),
              title: const Text('Artist Name'),
              subtitle: const Text('Track Name'),
              trailing: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.more_horiz),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  const TrackArtwork(
                    size: TrackArtworkSize.large,
                    orientation: TrackArtworkOrientation.landscape,
                  ),
                  const SizedBox(width: 20),
                  // Line chart on the right
                  Expanded(
                    child: SizedBox(
                      height: 120,
                      child: LineChart(points: generatePoints()),
                    ),
                  ),
                ],
              ),
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Buy'),
                Tab(text: 'Sell'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _OrderForm(modeLabel: 'Buy'),
                  _OrderForm(modeLabel: 'Sell'),
                ],
              ),
            ),
          ],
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
            'Available cash: \$2,500.00',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // TODO: handle confirm
              },
              child: Text('Confirm $modeLabel'),
            ),
          ),
        ],
      ),
    );
  }
}