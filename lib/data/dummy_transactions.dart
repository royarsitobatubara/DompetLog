import 'package:dompetlog/core/app_image.dart';
import 'package:dompetlog/data/model/transaction_model.dart';

final List<TransactionModel> dummyTransactions = [
  const TransactionModel(
    id: 1,
    title: 'Makan Siang Nasi Padang',
    category: 'Makanan',
    type: 'expense',
    amount: 32000,
    date: '30 Nov 2026',
    iconPath: AppImage.food,
    colorHex: 0xFFEE6C00, // Oranye
  ),
  const TransactionModel(
    id: 2,
    title: 'Gaji Bulanan',
    category: 'Gaji',
    type: 'income',
    amount: 5500000,
    date: '29 Nov 2026',
    iconPath: AppImage.salary,
    colorHex: 0xFF16A34A, // Hijau
  ),
  const TransactionModel(
    id: 3,
    title: 'Kopi Susu Gula Aren',
    category: 'Minuman',
    type: 'expense',
    amount: 22000,
    date: '28 Nov 2026',
    iconPath: AppImage.drink,
    colorHex: 0xFF8B5CF6, // Ungu
  ),
  const TransactionModel(
    id: 4,
    title: 'Isi Bensin Pertalite',
    category: 'Transportasi',
    type: 'expense',
    amount: 35000,
    date: '27 Nov 2026',
    iconPath: AppImage.motorbike,
    colorHex: 0xFF437BF3, // Biru
  ),
  const TransactionModel(
    id: 5,
    title: 'Proyek Desain UI Mobile',
    category: 'Freelance',
    type: 'income',
    amount: 1250000,
    date: '26 Nov 2026',
    iconPath: AppImage.freelance,
    colorHex: 0xFF0EA5E9, // Biru Langit
  ),
  const TransactionModel(
    id: 6,
    title: 'Token Listrik PLN',
    category: 'Tagihan',
    type: 'expense',
    amount: 102500,
    date: '25 Nov 2026',
    iconPath: AppImage.electric,
    colorHex: 0xFFF59E0B, // Kuning Amber
  ),
  const TransactionModel(
    id: 7,
    title: 'Belanja Kebutuhan Harian',
    category: 'Belanja',
    type: 'expense',
    amount: 185000,
    date: '24 Nov 2026',
    iconPath: AppImage.shopping,
    colorHex: 0xFFEC4899, // Pink
  ),
  const TransactionModel(
    id: 8,
    title: 'Paket Data Internet',
    category: 'Internet',
    type: 'expense',
    amount: 75000,
    date: '23 Nov 2026',
    iconPath: AppImage.wireless,
    colorHex: 0xFF4346E3, // Indigo
  ),
];