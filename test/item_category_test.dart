import 'package:do_vui_ai_thuong/models/item_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const vatPhamTroGiup = StoreItem(
    id: 'help-1',
    name: 'Trợ giúp',
    description: '',
    type: 'lifeline',
    effect: '',
    price: 10,
  );
  const khungAnh = StoreItem(
    id: 'frame-1',
    name: 'Khung',
    description: '',
    type: 'frame',
    effect: '',
    price: 10,
  );

  test('shows lifelines in the help category', () {
    expect(vatPhamTroGiup.matchesCategory('help'), isTrue);
    expect(khungAnh.matchesCategory('help'), isFalse);
  });

  test('shows every item in the all category', () {
    expect(vatPhamTroGiup.matchesCategory('all'), isTrue);
    expect(khungAnh.matchesCategory('all'), isTrue);
  });
}
