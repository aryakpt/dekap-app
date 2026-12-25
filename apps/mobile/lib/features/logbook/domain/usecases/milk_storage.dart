import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

const _fresh = {
  MilkLocation.room: Duration(hours: 4),
  MilkLocation.fridge: Duration(days: 4),
  MilkLocation.freezer: Duration(days: 180),
};
const _thawed = {
  MilkLocation.room: Duration(hours: 2),
  MilkLocation.fridge: Duration(hours: 24),
};

DateTime milkExpiry(DateTime expressedAt, MilkLocation location) =>
    expressedAt.add(_fresh[location]!);

List<MilkLocation> milkMoves(MilkBag bag, DateTime now) => [
      if (bag.isStored && !bag.isExpired(now))
        for (final l in MilkLocation.values)
          if (l != bag.location && !(bag.thawed && l == MilkLocation.freezer)) l
    ];

/// Memindahkan ASIP tidak pernah mengulang umur simpan dari awal: ASIP segar
/// tetap dihitung dari jam perah, ASIP cair dari saat keluar freezer.
MilkBag moveMilk(MilkBag bag, MilkLocation to, DateTime now) {
  if (!milkMoves(bag, now).contains(to)) {
    throw ArgumentError('ASIP tidak bisa dipindah');
  }
  final thawed = bag.thawed || bag.location == MilkLocation.freezer;
  final DateTime expiresAt;
  if (thawed) {
    final limit = now.add(_thawed[to]!);
    expiresAt = bag.expiresAt.isBefore(limit) ? bag.expiresAt : limit;
  } else if (to == MilkLocation.room) {
    final limit = now.add(_fresh[to]!);
    expiresAt = bag.expiresAt.isBefore(limit) ? bag.expiresAt : limit;
  } else {
    expiresAt = milkExpiry(bag.at, to);
  }
  return MilkBag(
      id: bag.id,
      at: bag.at,
      ml: bag.ml,
      location: to,
      expiresAt: expiresAt,
      thawed: thawed);
}

MilkBag closeMilk(MilkBag bag, MilkStatus status, DateTime now) {
  if (status == MilkStatus.used && bag.isExpired(now)) {
    throw ArgumentError('ASIP sudah kedaluwarsa');
  }
  return MilkBag(
      id: bag.id,
      at: bag.at,
      ml: bag.ml,
      location: bag.location,
      expiresAt: bag.expiresAt,
      thawed: bag.thawed,
      status: status,
      closedAt: now);
}

List<MilkBag> milkQueue(Iterable<MilkBag> bags, MilkLocation location) => [
      for (final b in bags)
        if (b.isStored && b.location == location) b
    ]..sort((a, b) => a.at.compareTo(b.at));
