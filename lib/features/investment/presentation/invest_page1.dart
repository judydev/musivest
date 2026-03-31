import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:musivest/core/constants.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/account/data/repositories/account_repository.dart';
import 'package:musivest/features/auth/data/datasources/supabase_auth_provider.dart';
import 'package:musivest/features/investment/data/cache/monthly_popularity_percent_change_cache.dart';
import 'package:musivest/features/investment/data/cache/tastemaker_scores_cache.dart';
import 'package:musivest/features/investment/data/cache/user_track_investments_cache.dart';
import 'package:musivest/features/investment/data/repositories/investment_repository.dart';
import 'package:musivest/features/investment/presentation/artist_track_list_tile.dart';
import 'package:musivest/features/investment/presentation/track_artwork.dart';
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
  late final Future<double> _availableAmountFuture =
      AccountRepository().getAvailableAmount();
  late final Future<double> _investedAmountFuture = _getInvestedAmountFuture();

  Future<double> _getInvestedAmountFuture() async {
    final list = await UserTrackInvestmentsCache.instance.getOrFetch();
    final ti = list.where((t) => t.track.id == widget.trackId).firstOrNull;
    if (ti == null) return 0;
    final investedAmount = ti.trackInvestments.fold<double>(
      0,
      (acc, inv) => acc + inv.investmentAmount,
    );
    final scores = await TastemakerScoresCache.instance.getOrFetch();
    final idx = scores.trackInvestmentsList.indexWhere(
      (t) => t.track.id == widget.trackId,
    );
    final percentChange = idx >= 0 && idx < scores.percentChanges.length
        ? scores.percentChanges[idx]
        : defaultPercentChange;
    return investedAmount * (1 + (percentChange / 100));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            children: [
              ArtistTrackListTile(
                artistName: widget.artistName,
                trackName: widget.trackName,
                imageUrl: widget.artistImageUrl,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: TrackArtwork(
                          imageUrl: widget.artworkUrl,
                          size: TrackArtworkSize.large,
                          orientation: TrackArtworkOrientation.landscape,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: FutureBuilder<List<ChartPoint>>(
                          future: MonthlyPopularityPercentChangeCache.instance
                              .getTrackOrFetch(widget.trackId),
                        builder: (context, snapshot) {
                          final points = snapshot.data ?? [];
                          return TrackMonthlyPopularityPercentageChangeLineChart(
                            points: points);
                        },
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
              _OrderForm(
                key: ValueKey(_selectedIndex),
                modeLabel: _selectedIndex == 0 ? 'Buy' : 'Sell',
                trackId: widget.trackId,
                isBuy: _selectedIndex == 0,
                availableAmountFuture: _availableAmountFuture,
                investedAmountFuture: _investedAmountFuture,
              ),
            ],
          ),
        ),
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

/// Restricts input to positive numbers with at most 2 decimal places.
class _DecimalAmountFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final buffer = StringBuffer();
    bool hasDecimal = false;
    int decimalPlaces = 0;
    for (final char in newValue.text.split('')) {
      if (char == '.') {
        if (hasDecimal) continue;
        hasDecimal = true;
        buffer.write(char);
      } else if (char.codeUnitAt(0) >= 0x30 && char.codeUnitAt(0) <= 0x39) {
        if (hasDecimal) {
          if (decimalPlaces >= 2) continue;
          decimalPlaces++;
        }
        buffer.write(char);
      }
    }
    final result = buffer.toString();
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({
    super.key,
    required this.modeLabel,
    required this.trackId,
    required this.isBuy,
    required this.availableAmountFuture,
    required this.investedAmountFuture,
  });

  final String modeLabel;
  final String trackId;
  final bool isBuy;
  final Future<double> availableAmountFuture;
  final Future<double> investedAmountFuture;

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<_OrderForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _investmentRepository = InvestmentRepository();
  double? _availableAmount;
  double? _investedAmount;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    widget.availableAmountFuture.then((v) {
      if (mounted) setState(() => _availableAmount = v);
    });
    widget.investedAmountFuture.then((v) {
      if (mounted) setState(() => _investedAmount = v);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (!SupabaseAuthProvider.isNonAnonymousUser) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anonymous users cannot perform this action. Please log in with a non-anonymous account.'),
        ),
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.trackId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Track ID is required'),
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final amount = double.parse(_amountController.text.trim());
      await _investmentRepository.insertInvestment(
        trackId: widget.trackId,
        action: widget.isBuy ? 'buy' : 'sell',
        amount: amount,
      );
      UserTrackInvestmentsCache.instance.invalidate();
      TastemakerScoresCache.instance.invalidate();
      MonthlyPopularityPercentChangeCache.instance.invalidate();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.modeLabel} order confirmed'),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  double? get _maxAmount =>
      widget.isBuy ? _availableAmount : _investedAmount;

  bool get _canConfirm =>
      widget.isBuy || (_investedAmount != null && _investedAmount! > 0);

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter an amount';
    }
    final parsed = double.tryParse(value);
    if (parsed == null) return 'Enter a valid number';
    if (parsed <= 0) return 'Amount must be positive';
    // Check decimal places
    final parts = value.split('.');
    if (parts.length == 2 && parts[1].length > 2) {
      return 'Maximum 2 decimal places';
    }
    final max = _maxAmount;
    if (max != null && parsed > max) {
      final label = widget.isBuy ? 'available cash' : 'current investment';
      return 'Amount cannot exceed $label (\$${max.toStringAsFixed(2)})';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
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
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [_DecimalAmountFormatter()],
                    validator: _validateAmount,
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
                      errorStyle: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Available cash (Buy) or Current investment (Sell)
            widget.isBuy
                ? FutureBuilder<double>(
                    future: widget.availableAmountFuture,
                    builder: (context, snapshot) {
                      final amountStr = snapshot.hasData
                          ? '\$${snapshot.data!.toStringAsFixed(2)}'
                          : snapshot.hasError
                              ? '—'
                              : '...';
                      return Text(
                        'Available cash: $amountStr',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  )
                : FutureBuilder<double>(
                    future: widget.investedAmountFuture,
                    builder: (context, snapshot) {
                      final amountStr = snapshot.hasData
                          ? '\$${snapshot.data!.toStringAsFixed(2)}'
                          : snapshot.hasError
                              ? '—'
                              : '...';
                      return Text(
                        'Current investment: $amountStr',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeBlue,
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
                onPressed: _canConfirm && !_isSubmitting ? _submitOrder : null,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Confirm'),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}