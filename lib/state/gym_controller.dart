import 'package:material_ui/material_ui.dart';

import '../data/gym_database.dart';
import '../data/records.dart';
import '../domain/membership_rules.dart';

enum MemberFilter { all, active, expiring, expired }

enum CheckInResult { ok, alreadyToday, expired }

class DeskStats {
  const DeskStats({
    required this.members,
    required this.active,
    required this.expiring,
    required this.expired,
    required this.checkedInToday,
  });

  final int members;
  final int active;
  final int expiring;
  final int expired;
  final int checkedInToday;
}

class GymController extends ChangeNotifier {
  GymController(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final GymDatabase _db;
  final DateTime Function() _now;

  bool loading = true;
  String? error;
  int tabIndex = 0;
  MemberFilter filter = MemberFilter.all;
  String query = '';

  List<Plan> plans = [];
  List<Member> members = [];
  List<CheckIn> checkIns = [];

  DateTime get today => _now();

  Future<void> load() async {
    final firstLoad = plans.isEmpty && members.isEmpty && error == null;
    if (firstLoad) {
      loading = true;
      notifyListeners();
    }
    try {
      final loadedPlans = await _db.plans();
      final loadedMembers = await _db.members();
      final loadedCheckIns = await _db.checkIns();
      plans = loadedPlans;
      members = loadedMembers;
      checkIns = loadedCheckIns;
      error = null;
    } catch (_) {
      error = 'Could not read the membership records.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void setTab(int index) {
    if (tabIndex == index) return;
    tabIndex = index;
    notifyListeners();
  }

  void showMembers(MemberFilter next) {
    filter = next;
    query = '';
    tabIndex = 1;
    notifyListeners();
  }

  void setFilter(MemberFilter value) {
    if (filter == value) return;
    filter = value;
    notifyListeners();
  }

  void setQuery(String value) {
    if (value == query) return;
    query = value;
    notifyListeners();
  }

  Member? memberById(int id) {
    for (final member in members) {
      if (member.id == id) return member;
    }
    return null;
  }

  Plan? planById(int id) {
    for (final plan in plans) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  MembershipStatus statusOf(Member member) {
    return MembershipRules.statusOf(member.validUntil, today);
  }

  int daysLeftOf(Member member) {
    return MembershipRules.daysLeft(member.validUntil, today);
  }

  DeskStats get stats {
    var active = 0;
    var expiring = 0;
    var expired = 0;
    for (final member in members) {
      switch (statusOf(member)) {
        case MembershipStatus.active:
          active++;
        case MembershipStatus.expiring:
          expiring++;
        case MembershipStatus.expired:
          expired++;
      }
    }
    return DeskStats(
      members: members.length,
      active: active,
      expiring: expiring,
      expired: expired,
      checkedInToday: todaysCheckIns.length,
    );
  }

  List<Member> get expiringMembers {
    final list = members
        .where((member) => statusOf(member) == MembershipStatus.expiring)
        .toList();
    list.sort((a, b) => a.validUntil.compareTo(b.validUntil));
    return list;
  }

  List<CheckIn> get todaysCheckIns {
    final day = MembershipRules.dateOnly(today);
    return checkIns
        .where((item) => MembershipRules.dateOnly(item.at) == day)
        .toList();
  }

  List<CheckIn> checkInsFor(int memberId) {
    return checkIns.where((item) => item.memberId == memberId).toList();
  }

  List<Member> get visibleMembers {
    final text = query.trim().toLowerCase();
    final digits = text.replaceAll(RegExp(r'\D'), '');
    final list = members.where((member) {
      if (!_matchesFilter(member)) return false;
      if (text.isEmpty) return true;
      final nameMatch = member.name.toLowerCase().contains(text);
      final phoneMatch = digits.isNotEmpty && member.phone.contains(digits);
      return nameMatch || phoneMatch;
    }).toList();
    list.sort((a, b) {
      final byStatus = _urgency(a).compareTo(_urgency(b));
      if (byStatus != 0) return byStatus;
      final byDate = a.validUntil.compareTo(b.validUntil);
      if (byDate != 0) return byDate;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  bool _matchesFilter(Member member) {
    return switch (filter) {
      MemberFilter.all => true,
      MemberFilter.active => statusOf(member) == MembershipStatus.active,
      MemberFilter.expiring => statusOf(member) == MembershipStatus.expiring,
      MemberFilter.expired => statusOf(member) == MembershipStatus.expired,
    };
  }

  int _urgency(Member member) {
    return switch (statusOf(member)) {
      MembershipStatus.expired => 0,
      MembershipStatus.expiring => 1,
      MembershipStatus.active => 2,
    };
  }

  int countFor(MemberFilter value) {
    return switch (value) {
      MemberFilter.all => members.length,
      MemberFilter.active => stats.active,
      MemberFilter.expiring => stats.expiring,
      MemberFilter.expired => stats.expired,
    };
  }

  Future<String?> saveMember({
    int? id,
    required String name,
    required String phone,
    required int planId,
    required DateTime joinedOn,
    required String note,
  }) async {
    final cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final cleanNote = note.trim();
    final joined = MembershipRules.dateOnly(joinedOn);
    final plan = planById(planId);

    if (cleanName.length < 2) return "Enter the member's name.";
    if (digits.length != 10) return 'Enter a 10-digit phone number.';
    if (cleanNote.length > 140) return 'Keep the note under 140 characters.';
    if (plan == null) return 'Pick a plan.';
    if (members.any((member) => member.phone == digits && member.id != id)) {
      return 'A member with this phone already exists.';
    }

    try {
      if (id == null) {
        await _db.insertMember(
          name: cleanName,
          phone: digits,
          planId: planId,
          joinedOn: joined,
          validUntil: MembershipRules.endDate(joined, plan.durationDays),
          note: cleanNote,
        );
      } else {
        final existing = memberById(id);
        if (existing == null) return 'That member is no longer on the desk.';
        final samePeriod =
            existing.planId == planId &&
            MembershipRules.dateOnly(existing.joinedOn) == joined;
        await _db.updateMember(
          id: id,
          name: cleanName,
          phone: digits,
          planId: planId,
          joinedOn: joined,
          validUntil: samePeriod
              ? existing.validUntil
              : MembershipRules.endDate(joined, plan.durationDays),
          note: cleanNote,
        );
      }
      await load();
      return null;
    } catch (_) {
      return 'Could not save the member.';
    }
  }

  Future<DateTime?> renew(Member member) async {
    final plan = planById(member.planId);
    if (plan == null) return null;
    final until = MembershipRules.extendUntil(
      validUntil: member.validUntil,
      durationDays: plan.durationDays,
      today: today,
    );
    await _db.updateValidUntil(member.id, until);
    await load();
    return until;
  }

  Future<CheckInResult> checkIn(Member member) async {
    final day = MembershipRules.dateOnly(today);
    if (statusOf(member) == MembershipStatus.expired) {
      return CheckInResult.expired;
    }
    final already = checkIns.any(
      (item) =>
          item.memberId == member.id &&
          MembershipRules.dateOnly(item.at) == day,
    );
    if (already) return CheckInResult.alreadyToday;
    await _db.insertCheckIn(memberId: member.id, at: today);
    await load();
    return CheckInResult.ok;
  }

  Future<void> deleteMember(int id) async {
    await _db.deleteMember(id);
    await load();
  }
}

extension MemberFilterLabel on MemberFilter {
  String get label => switch (this) {
    MemberFilter.all => 'All',
    MemberFilter.active => 'Active',
    MemberFilter.expiring => 'Expiring',
    MemberFilter.expired => 'Expired',
  };
}
