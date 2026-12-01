/// The shared demo account a portfolio visitor uses to try the app without
/// signing up. The SAME credentials in every app of the portfolio, public on
/// purpose: the account only holds sample data, and `tool/seed_demo.py` puts
/// it back to the original every day.
///
/// The server keeps it from changing its own e-mail or password and from
/// deleting itself (`pocketbase/pb_migrations/1792800500_demo_account_guard.js`),
/// so one visitor cannot lock the next one out.
abstract final class DemoAccount {
  /// Also written in the migration above and in `tool/seed_demo.py`.
  static const email = 'demo@tektonsoftware.com.br';

  static const password = 'demo1234';

  /// The device label saved when a phone that was never asked signs in as the
  /// demo: without it the visitor would land on "Quem está usando?" instead of
  /// the list. It is also what the demo purchases show as who registered them.
  static const deviceUserName = 'Visitante';

  /// Whether [email] is the demo account. Case-insensitive, like PocketBase.
  static bool isDemo(String? email) => email != null && email.trim().toLowerCase() == DemoAccount.email;
}
