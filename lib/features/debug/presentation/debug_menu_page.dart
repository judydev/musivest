import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:musivest/core/app_open_count.dart';
import 'package:musivest/features/onboarding/presentation/tally_questionnaire_dialog.dart';
import 'package:musivest/features/feed/data/cache/home_page_cache.dart';
import 'package:musivest/features/investment/data/cache/tastemaker_scores_cache.dart';
import 'package:musivest/features/investment/data/cache/track_popularity_cache.dart';
import 'package:musivest/features/investment/data/cache/user_track_investments_cache.dart';

/// Debug menu - only use in debug builds.
class DebugMenuPage extends StatelessWidget {
  const DebugMenuPage({super.key});

  static bool get isAvailable => kDebugMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Menu'),
      ),
      body: ListView(
        children: [
          FutureBuilder<(int, bool)>(
            future: Future.wait([
              AppOpenCount.getCount(),
              AppOpenCount.hasQuestionnaireBeenAnswered(),
            ]).then((r) => (r[0] as int, r[1] as bool)),
            builder: (context, snapshot) {
              final count = snapshot.hasData ? snapshot.data!.$1 : (snapshot.hasError ? -1 : null);
              final answered = snapshot.hasData ? snapshot.data!.$2 : null;
              return ListTile(
                leading: const Icon(Icons.numbers),
                title: const Text('App open count'),
                subtitle: Text(
                  count != null && answered != null
                      ? '$count (Tally shows on 2nd and 5th)\nTally questionnaire: ${answered ? "Answered" : "Not answered"}'
                      : '...',
                ),
                trailing: count != null && count >= 0
                    ? Text('$count', style: Theme.of(context).textTheme.titleMedium)
                    : null,
              );
            },
          ),
          
          const Divider(),
          ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: const Text('Show Tally questionnaire'),
            subtitle: const Text('Open the survey popup'),
            onTap: () async {
              await TallyQuestionnaireDialog.show(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Reset app open count'),
            subtitle: const Text('Set count to 0 (Tally shows on 2nd, 5th)'),
            onTap: () async {
              await AppOpenCount.resetCount();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App open count reset')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.quiz),
            title: const Text('Reset Tally questionnaire'),
            subtitle: const Text('Clear questionnaire shown flag + reset count'),
            onTap: () async {
              await AppOpenCount.resetQuestionnaire();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Questionnaire reset. Restart app.')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services),
            title: const Text('Clear all caches'),
            subtitle: const Text('Home, investments, tastemaker, popularity'),
            onTap: () async {
              await _clearAllCaches();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Caches cleared')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  static Future<void> _clearAllCaches() async {
    HomePageCache.instance.invalidate();
    UserTrackInvestmentsCache.instance.invalidate();
    TastemakerScoresCache.instance.invalidate();
    TrackPopularityCache.instance.invalidate();
  }
}
