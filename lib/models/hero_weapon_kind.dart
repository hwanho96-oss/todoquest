/// Weapon family used to choose the hero attack sheet and its VFX.
enum HeroWeaponKind { sword, staff, bow }

/// Maps a shop weapon id to its attack kind.
///
/// No equipped weapon and unknown ids fall back to [HeroWeaponKind.sword].
HeroWeaponKind heroWeaponKindForId(String? weaponId) {
  switch (weaponId) {
    case 'weapon_bow':
      return HeroWeaponKind.bow;
    case 'weapon_staff':
      return HeroWeaponKind.staff;
    case 'weapon_wood_sword':
    case 'weapon_knight_sword':
      return HeroWeaponKind.sword;
    default:
      return HeroWeaponKind.sword;
  }
}
