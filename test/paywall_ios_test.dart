import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/pages/paywall_page.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gives [showPaywallBottomSheet] a fixed auth state without a repository.
class _StubAuthBloc extends Cubit<AuthState> implements AuthBloc {
  _StubAuthBloc(super.initialState);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The Android paywall reads the profile to tell "expired" from "new".
class _StubProfileCubit extends Cubit<ProfileState> implements ProfileCubit {
  _StubProfileCubit() : super(const ProfileInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<AppLocalizations> _openSheet(WidgetTester tester, AuthState auth) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => _StubAuthBloc(auth)),
        BlocProvider<ProfileCubit>(create: (_) => _StubProfileCubit()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context)!;
            return TextButton(
              onPressed: () => showPaywallBottomSheet(context),
              child: const Text('open'),
            );
          },
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return l10n;
}

void main() {
  testWidgets(
    'iOS: signed-in user sees only the neutral subscribers-only notice',
    (tester) async {
      final l10n = await _openSheet(tester, Authenticated());

      expect(find.text(l10n.subscribers_only_title), findsOneWidget);
      expect(find.text(l10n.subscribers_only_message), findsOneWidget);
      expect(find.text(l10n.subscribers_only_close), findsOneWidget);
      expect(find.text(l10n.paywall_message), findsNothing);
      expect(find.text(l10n.fill_information), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS: guest sees the notice with a Login button',
    (tester) async {
      final l10n = await _openSheet(tester, AuthInitial());

      expect(find.text(l10n.subscribers_only_message), findsOneWidget);
      expect(find.text(l10n.auth_login), findsOneWidget);
      expect(find.text(l10n.paywall_message), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android: the regular paywall is unchanged',
    (tester) async {
      final l10n = await _openSheet(tester, Authenticated());

      expect(find.text(l10n.paywall_message), findsOneWidget);
      expect(find.text(l10n.subscribers_only_message), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
