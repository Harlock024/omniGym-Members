import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/branch.dart';
import '../models/check_in.dart';
import '../models/member.dart';
import '../models/tenant.dart';
import '../repositories/branch_repository.dart';
import '../repositories/member_repository.dart';
import '../repositories/plan_repository.dart';
import '../utils/combine_latest.dart';

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authStateProvider = StreamProvider<User?>(
    (ref) => ref.watch(firebaseAuthProvider).authStateChanges());

final currentUserProvider =
    Provider<User?>((ref) => ref.watch(authStateProvider).valueOrNull);

final memberRepositoryProvider = Provider<MemberRepository>(
    (ref) => MemberRepository(ref.watch(firestoreProvider)));

final branchRepositoryProvider = Provider<BranchRepository>(
    (ref) => BranchRepository(ref.watch(firestoreProvider)));

final planRepositoryProvider = Provider<PlanRepository>(
    (ref) => PlanRepository(ref.watch(firestoreProvider)));

/// El socio NO tiene documento en la colección `users` (esa colección es solo
/// para staff/owner/superuser). Su documento vive en
/// `tenants/{tid}/members/{id}` y se localiza por el campo `uid` mediante un
/// collectionGroup sobre `members`.
final currentMemberProvider = StreamProvider<Member?>((ref) async* {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    yield null;
    return;
  }
  yield* ref
      .watch(firestoreProvider)
      .collectionGroup('members')
      .where('uid', isEqualTo: user.uid)
      .limit(1)
      .snapshots()
      .map((snap) =>
          snap.docs.isEmpty ? null : Member.fromFirestore(snap.docs.first));
});

/// Deriva tenant_id y member_id del documento del socio ya resuelto.
final currentMemberLinkProvider =
    FutureProvider<({String tenantId, String memberId})?>((ref) async {
  final member = await ref.watch(currentMemberProvider.future);
  if (member == null) return null;
  return (tenantId: member.tenantId, memberId: member.id);
});

final activeTenantIdFutureProvider = FutureProvider<String?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final token = await user.getIdTokenResult();
  final fromClaims = token.claims?['tenant_id'] as String?;
  if (fromClaims != null) return fromClaims;
  // Members carry tenant_id in their users/{uid} link doc, not in claims.
  final link = await ref.watch(currentMemberLinkProvider.future);
  return link?.tenantId;
});

final activeTenantProvider = StreamProvider<Tenant?>((ref) async* {
  final tenantId = await ref.watch(activeTenantIdFutureProvider.future);
  if (tenantId == null) {
    yield null;
    return;
  }
  yield* ref
      .watch(firestoreProvider)
      .collection('tenants')
      .doc(tenantId)
      .snapshots()
      .map((s) => s.exists ? Tenant.fromFirestore(s) : null);
});

final branchesProvider =
    StreamProvider.family<List<Branch>, String>((ref, tenantId) {
  return ref.watch(branchRepositoryProvider).watchAll(tenantId);
});

/// Merges the current member's check-ins across all of their allowed branches,
/// sorted newest-first.
final memberCheckInsProvider =
    StreamProvider.autoDispose<List<CheckInEntry>>((ref) async* {
  final member = await ref.watch(currentMemberProvider.future);
  if (member == null || member.allowedBranches.isEmpty) {
    yield <CheckInEntry>[];
    return;
  }
  final repo = ref.watch(branchRepositoryProvider);
  final streams = member.allowedBranches
      .map((branchId) =>
          repo.watchMemberCheckIns(member.tenantId, branchId, member.id, limit: 30))
      .toList();
  yield* combineLatest(streams).map((lists) {
    final all = lists.expand((l) => l).map(CheckInEntry.fromMap).toList();
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  });
});
