import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/error/failures.dart';
import 'package:tenms/core/paging/paging_state.dart';

void main() {
  final initial = PagingState<int>.initial();

  test('a full page keeps the list open; a short page ends it', () {
    final full = initial.afterLoad(
      Right(List.generate(20, (i) => i)),
      page: 1,
      pageSize: 20,
    );
    expect(full.endOfList, isFalse);
    expect(full.nextPage, 2);
    final last = full.afterLoad(const Right([20, 21]), page: 2, pageSize: 20);
    expect(last.items.length, 22);
    expect(last.endOfList, isTrue);
  });

  test('page 1 replaces items (refresh)', () {
    final s = initial.afterLoad(const Right([1, 2]), page: 1, pageSize: 20);
    expect(s.afterLoad(const Right([9]), page: 1, pageSize: 20).items, [9]);
  });

  test('errors keep loaded items', () {
    final s = initial.afterLoad(const Right([1, 2]), page: 1, pageSize: 2);
    final e = s.afterLoad(Left(ServerFailure('down')), page: 2, pageSize: 2);
    expect(e.items, [1, 2]);
    expect(e.status, PagingStatus.error);
    expect(e.errorMessage, 'down');
  });

  test('empty first page → empty status', () {
    expect(
      initial.afterLoad(const Right(<int>[]), page: 1, pageSize: 20).status,
      PagingStatus.empty,
    );
  });
}
