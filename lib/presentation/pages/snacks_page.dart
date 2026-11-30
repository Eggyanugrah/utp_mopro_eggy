import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../core/utils/image_utils.dart';
import '../../domain/entities/snack_item.dart';
import '../providers/snack_provider.dart';
import '../widgets/responsive_container.dart';

class SnacksPage extends ConsumerStatefulWidget {
  const SnacksPage({super.key});

  @override
  ConsumerState<SnacksPage> createState() => _SnacksPageState();
}

class _SnacksPageState extends ConsumerState<SnacksPage> {
  String _search = '';
  String _categoryFilter = 'Semua Menu';

  final _categories = [
    'Semua Menu',
    'Combo Hemat',
    'Popcorn',
    'Makanan',
    'Minuman & Kopi',
  ];

  List<SnackItem> _filtered(List<SnackItem> all) {
    var list = all;
    if (_categoryFilter != 'Semua Menu') {
      list = list.where((s) => s.category == _categoryFilter).toList();
    }
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final snacksAsync = ref.watch(snackItemsProvider);

    return Scaffold(
      backgroundColor: bg,
      body: snacksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (snacks) {
          final filtered = _filtered(snacks);
          final outOfStockCount = snacks.where((s) => s.stock <= 0).length;
          final totalStock = snacks.fold(0, (sum, s) => sum + s.stock);

          return ResponsiveContainer(
            child: Column(
              children: [
              // Header Admin
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: LayoutBuilder(
                  builder: (ctx, constraints) {
                    final isCompact = constraints.maxWidth < 520;
                    final titleBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('🍿', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'KELOLA MAKANAN & MINUMAN (ADMIN)',
                                style: GoogleFonts.inter(
                                  color: AppColors.amber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Menu & Manajemen Stok Bioskop',
                          style: GoogleFonts.inter(
                            color: textColor,
                            fontSize: isCompact ? 17 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${snacks.length} menu • Total stok: $totalStock pcs'
                          '${outOfStockCount > 0 ? ' • $outOfStockCount habis' : ''}',
                          style: GoogleFonts.inter(
                              color: mutedColor, fontSize: 13),
                        ),
                      ],
                    );
                    final addBtn = ElevatedButton.icon(
                      onPressed: () => _openFormDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Tambah Menu'),
                    );
                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          titleBlock,
                          const SizedBox(height: 12),
                          addBtn,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: titleBlock),
                        const SizedBox(width: 12),
                        addBtn,
                      ],
                    );
                  },
                ),
              ),

              // Search & Filter
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: GoogleFonts.inter(color: textColor),
                      decoration: const InputDecoration(
                        hintText: 'Cari nama menu makanan atau minuman...',
                        prefixIcon: Icon(Icons.search, size: 18),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final sel = _categoryFilter == cat;
                          return GestureDetector(
                            onTap: () => setState(() => _categoryFilter = cat),
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: sel ? AppColors.amber : cardBg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: sel ? AppColors.amber : borderColor),
                              ),
                              child: Text(
                                _catEmoji(cat) + cat,
                                style: GoogleFonts.inter(
                                  color: sel ? Colors.black : mutedColor,
                                  fontSize: 12,
                                  fontWeight: sel
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Menu Grid / List (Responsif: 2 kolom di Web/Tablet, 1 kolom dinamis di Mobile)
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'Menu tidak ditemukan',
                          style: GoogleFonts.inter(color: mutedColor),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (ctx, constraints) {
                          Widget buildCard(SnackItem item) => _AdminSnackCard(
                                item: item,
                                isDark: isDark,
                                onChangeImage: () => _pickImageForItem(item),
                                onIncrementStock: () => ref
                                    .read(snackItemsProvider.notifier)
                                    .adjustStock(item.id, 1),
                                onDecrementStock: () => ref
                                    .read(snackItemsProvider.notifier)
                                    .adjustStock(item.id, -1),
                                onAddBulkStock: () => ref
                                    .read(snackItemsProvider.notifier)
                                    .adjustStock(item.id, 10),
                                onEdit: () => _openFormDialog(existing: item),
                                onDelete: () => _confirmDelete(item),
                              );

                          if (constraints.maxWidth >= 760) {
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisExtent: 165,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (ctx, i) => buildCard(filtered[i]),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                            itemCount: filtered.length,
                            itemBuilder: (ctx, i) => buildCard(filtered[i]),
                          );
                        },
                      ),
              ),
            ],
            ),
          );
        },
      ),
    );
  }

  String _catEmoji(String cat) {
    switch (cat) {
      case 'Combo Hemat':
        return '🎁 ';
      case 'Popcorn':
        return '🍿 ';
      case 'Makanan':
        return '🧀 ';
      case 'Minuman & Kopi':
        return '☕ ';
      default:
        return '🍽️ ';
    }
  }

  Future<void> _pickImageForItem(SnackItem item) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 80,
    );
    if (xFile != null) {
      final dataUrl = await xFileToDataUrl(xFile);
      await ref
          .read(snackItemsProvider.notifier)
          .updateItemImage(item.id, dataUrl);
    }
  }

  void _confirmDelete(SnackItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Menu?',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Text('Menu "${item.name}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(snackItemsProvider.notifier).deleteItem(item.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${item.name}" dihapus')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rose, foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _openFormDialog({SnackItem? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final sizeCtrl = TextEditingController(text: existing?.size ?? 'Regular');
    final priceCtrl =
        TextEditingController(text: existing?.price.toString() ?? '35000');
    final stockCtrl =
        TextEditingController(text: existing?.stock.toString() ?? '20');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final emojiCtrl = TextEditingController(text: existing?.emoji ?? '🍿');
    String category = existing?.category ?? 'Combo Hemat';
    bool popular = existing?.popular ?? false;
    String? customImagePath = existing?.customImagePath;

    final editableCategories = [
      'Combo Hemat',
      'Popcorn',
      'Makanan',
      'Minuman & Kopi',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setState2) => AlertDialog(
          title: Text(
            existing == null ? 'Tambah Menu Baru' : 'Edit Menu',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          final picker = ImagePicker();
                          final xFile = await picker.pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 600,
                            imageQuality: 80,
                          );
                          if (xFile != null) {
                            final url = await xFileToDataUrl(xFile);
                            setState2(() => customImagePath = url);
                          }
                        },
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.amber),
                          ),
                          child: customImagePath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: buildAnyImageWidget(
                                    customImagePath!,
                                    width: 64,
                                    height: 64,
                                  ),
                                )
                              : const Icon(Icons.add_a_photo_outlined,
                                  color: AppColors.amber),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: emojiCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Emoji (jika tanpa foto)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Menu *'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: editableCategories.contains(category)
                        ? category
                        : editableCategories.first,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: editableCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState2(() => category = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sizeCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Ukuran / Paket'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Harga (Rp)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: stockCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Stok (pcs)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  CheckboxListTile(
                    title: Text('Tandai Menu Favorit',
                        style: GoogleFonts.inter(fontSize: 13)),
                    value: popular,
                    activeColor: AppColors.amber,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => setState2(() => popular = v ?? false),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                final item = SnackItem(
                  id: existing?.id ?? const Uuid().v4(),
                  name: name,
                  category: category,
                  size: sizeCtrl.text.trim().isEmpty
                      ? 'Regular'
                      : sizeCtrl.text.trim(),
                  price: int.tryParse(priceCtrl.text.trim()) ?? 0,
                  stock: (int.tryParse(stockCtrl.text.trim()) ?? 0)
                      .clamp(0, 9999),
                  emoji: emojiCtrl.text.trim().isEmpty
                      ? '🍿'
                      : emojiCtrl.text.trim(),
                  popular: popular,
                  description: descCtrl.text.trim(),
                  customImagePath: customImagePath,
                );

                Navigator.pop(ctx);
                if (existing == null) {
                  await ref.read(snackItemsProvider.notifier).addItem(item);
                } else {
                  await ref.read(snackItemsProvider.notifier).updateItem(item);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: Colors.black,
              ),
              child: Text(existing == null ? 'Tambah' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSnackCard extends StatelessWidget {
  final SnackItem item;
  final bool isDark;
  final VoidCallback onChangeImage;
  final VoidCallback onIncrementStock;
  final VoidCallback onDecrementStock;
  final VoidCallback onAddBulkStock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminSnackCard({
    required this.item,
    required this.isDark,
    required this.onChangeImage,
    required this.onIncrementStock,
    required this.onDecrementStock,
    required this.onAddBulkStock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    final Color stockColor = item.stock <= 0
        ? AppColors.rose
        : (item.stock <= 5 ? AppColors.amber : AppColors.statusNowShowing);
    final String stockLabel = item.stock <= 0
        ? 'Stok Habis'
        : 'Stok: ${item.stock}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          // Image / emoji
          GestureDetector(
            onTap: onChangeImage,
            child: Stack(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBg : AppColors.lightBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: item.customImagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: buildAnyImageWidget(
                            item.customImagePath!,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            fallback: Center(
                              child: Text(item.emoji,
                                  style: const TextStyle(fontSize: 32)),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(item.emoji,
                              style: const TextStyle(fontSize: 32))),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        size: 11, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Info + Admin Controls
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: stockColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: stockColor.withOpacity(0.4)),
                      ),
                      child: Text(
                        stockLabel,
                        style: GoogleFonts.inter(
                          color: stockColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.category} • ${item.size}',
                  style: GoogleFonts.inter(color: mutedColor, fontSize: 11),
                ),
                if (item.description.isNotEmpty)
                  Text(
                    item.description,
                    style: GoogleFonts.inter(color: mutedColor, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatRupiah(item.price),
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Stock quick controls
                    _MiniIconBtn(
                      icon: Icons.remove,
                      onTap: onDecrementStock,
                      color: mutedColor,
                      bgColor: borderColor,
                    ),
                    _MiniIconBtn(
                      icon: Icons.add,
                      onTap: onIncrementStock,
                      color: Colors.black,
                      bgColor: AppColors.amber,
                    ),
                    GestureDetector(
                      onTap: onAddBulkStock,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.statusNowShowing.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color:
                                  AppColors.statusNowShowing.withOpacity(0.4)),
                        ),
                        child: Text(
                          '+10 Stok',
                          style: GoogleFonts.inter(
                            color: AppColors.statusNowShowing,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    // Edit & Delete
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_outlined,
                                size: 13, color: AppColors.amber),
                            const SizedBox(width: 3),
                            Text(
                              'Edit',
                              style: GoogleFonts.inter(
                                color: AppColors.amber,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.rose.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.delete_outline,
                            size: 14, color: AppColors.rose),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color bgColor;

  const _MiniIconBtn({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}
