import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_header.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/community/presentation/follow_button.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/fakedata.dart';

class UserProfileBottomSheetView extends StatelessWidget {
  const UserProfileBottomSheetView({
    super.key,
    required this.user,
    this.bundle,
  });

  final AppUser user;
  final FakeDataBundle? bundle;

  @override
  Widget build(BuildContext context) {
    if (bundle == null) {
      return FutureBuilder<FakeDataBundle>(
        future: loadFakeDataBundle(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return UserProfileBottomSheetView(
            user: user,
            bundle: snapshot.data,
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          ProfileHeader(user: user),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FollowButton(userId: user.id),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: _InvestmentActivityTabContent(user: user, bundle: bundle),
            ),
          ),
        ],
      ),
    );
  }
}

/// Investment feed history: list of investment activities using FeedCard.
class _InvestmentActivityTabContent extends StatelessWidget {
  const _InvestmentActivityTabContent({required this.user, this.bundle});

  final AppUser user;
  final FakeDataBundle? bundle;

  @override
  Widget build(BuildContext context) {
    if (bundle == null) {
      return const SizedBox.shrink();
    }
    final trackInvestments = bundle!.trackInvestmentsList
        .where((ti) => ti.userId == user.id && ti.trackInvestments.isNotEmpty)
        .toList();
    final items = trackInvestments.isEmpty ? bundle!.myTrackInvestments : trackInvestments;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: FeedCard(trackInvestments: items[index]),
        );
      },
    );
  }
}
