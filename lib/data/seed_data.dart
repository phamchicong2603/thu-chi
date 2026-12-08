import '../models/category.dart';
import '../models/wallet.dart';

/// Danh mục mặc định kiểu sổ thu chi cá nhân (tiếng Việt).
List<Category> defaultCategories({required DateTime now}) {
  Category income(String id, String name, String icon) => Category(
        id: id,
        name: name,
        type: CategoryType.income,
        icon: icon,
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      );

  Category expense(String id, String name, String icon) => Category(
        id: id,
        name: name,
        type: CategoryType.expense,
        icon: icon,
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      );

  return [
    income('inc_luong', 'Lương', 'payments'),
    income('inc_thuong', 'Thưởng', 'emoji_events'),
    income('inc_kinhdoanh', 'Kinh doanh', 'storefront'),
    income('inc_dautu', 'Đầu tư', 'trending_up'),
    income('inc_quatang', 'Quà tặng', 'card_giftcard'),
    income('inc_khac', 'Thu khác', 'add_circle'),
    expense('exp_anuong', 'Ăn uống', 'restaurant'),
    expense('exp_dilai', 'Đi lại', 'directions_car'),
    expense('exp_nhao', 'Nhà ở', 'home'),
    expense('exp_diennuoc', 'Điện nước', 'bolt'),
    expense('exp_muasam', 'Mua sắm', 'shopping_bag'),
    expense('exp_yte', 'Y tế', 'local_hospital'),
    expense('exp_giaoduc', 'Giáo dục', 'school'),
    expense('exp_giaitri', 'Giải trí', 'sports_esports'),
    expense('exp_canhan', 'Cá nhân', 'person'),
    expense('exp_khac', 'Chi khác', 'more_horiz'),
  ];
}

List<Wallet> defaultWallets({required DateTime now}) {
  return [
    Wallet(
      id: 'w_tienmat',
      name: 'Tiền mặt',
      initialBalance: 0,
      note: 'Ví mặc định',
      createdAt: now,
      updatedAt: now,
    ),
    Wallet(
      id: 'w_nganhang',
      name: 'Tài khoản ngân hàng',
      initialBalance: 0,
      note: '',
      createdAt: now,
      updatedAt: now,
    ),
  ];
}
