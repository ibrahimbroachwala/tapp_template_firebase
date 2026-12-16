/// The signed-in user, independent of the backend (Supabase or Firebase).
class AppUser {
  const AppUser({required this.id, this.email, this.displayName, this.photoUrl});

  /// The backend's user id. Also used as the PostHog and RevenueCat user id.
  final String id;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  /// The best name to show: display name, else the part of the email before "@".
  String? get nameOrEmail {
    if (displayName != null && displayName!.trim().isNotEmpty) return displayName!.trim();
    // Apple's private relay addresses are random, not names.
    if (email == null || email!.endsWith('privaterelay.appleid.com')) return null;
    return email!.split('@').first;
  }

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.email == email &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(id, email, displayName, photoUrl);
}
