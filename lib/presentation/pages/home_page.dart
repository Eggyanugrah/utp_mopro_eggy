import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/movie.dart';
import '../pages/snacks_page.dart';
import '../pages/stats_page.dart';
import '../pages/tickets_page.dart';
import '../pages/watchlist_page.dart';
import '../providers/movie_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/responsive_container.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _selectedIndex = 0;

  final _pages = const [
    WatchlistPage(),
    SnacksPage(),
    TicketsPage(),
    StatsPage(),
  ];

  final _navItems = const [
    NavigationDestination(
      icon: Icon(Icons.movie_filter_outlined),
      selectedIcon: Icon(Icons.movie_filter),
      label: 'List Film',
    ),
    NavigationDestination(
      icon: Icon(Icons.restaurant_menu_outlined),
      selectedIcon: Icon(Icons.restaurant_menu),
      label: 'Makanan',
    ),
    NavigationDestination(
      icon: Icon(Icons.confirmation_number_outlined),
      selectedIcon: Icon(Icons.confirmation_number),
      label: 'Tiket',
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: 'Statistik',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceBg =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final moviesAsync = ref.watch(movieListProvider);
    final pendingTicketCount = moviesAsync.valueOrNull
            ?.where((m) =>
                m.status == MovieStatus.now_showing && !m.ticketConfirmed)
            .length ??
        0;

    return Scaffold(
      body: Column(
        children: [
          // Top AppBar / Header
          Container(
            decoration: BoxDecoration(
              color: surfaceBg,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: SafeArea(
              bottom: false,
              child: ResponsiveContainer(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    // Logo
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/logo/cinebox-logo.jpg',
                        width: 36,
                        height: 36,
                        errorBuilder: (_, __, ___) => Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.amber,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.movie,
                              color: Colors.black, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CineBox Admin',
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Kelola List Film, Menu Makanan & Tiket',
                            style: GoogleFonts.inter(
                                color: mutedColor, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // Nav tabs (desktop style)
                    if (MediaQuery.sizeOf(context).width >= 800) ...[
                      ..._navItems.asMap().entries.map((e) {
                        final i = e.key;
                        final item = e.value;
                        final selected = _selectedIndex == i;
                        return Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedIndex = i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.amber
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (i == 2 && pendingTicketCount > 0)
                                    Container(
                                      width: 16,
                                      height: 16,
                                      margin:
                                          const EdgeInsets.only(right: 4),
                                      decoration: const BoxDecoration(
                                        color: AppColors.rose,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$pendingTicketCount',
                                          style: GoogleFonts.inter(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  Text(
                                    item.label,
                                    style: GoogleFonts.inter(
                                      color: selected
                                          ? Colors.black
                                          : mutedColor,
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                    ],
                    // Theme toggle
                    IconButton(
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: mutedColor,
                      ),
                      onPressed: () {
                        ref.read(themeProvider.notifier).toggle();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Page content
          Expanded(child: _pages[_selectedIndex]),
        ],
      ),

      // Bottom nav (mobile)
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 800
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) =>
                  setState(() => _selectedIndex = i),
              destinations: _navItems.asMap().entries.map((e) {
                final i = e.key;
                final item = e.value;
                if (i == 2 && pendingTicketCount > 0) {
                  return NavigationDestination(
                    icon: Badge(
                      label: Text('$pendingTicketCount'),
                      child: item.icon,
                    ),
                    selectedIcon: Badge(
                      label: Text('$pendingTicketCount'),
                      child: item.selectedIcon!,
                    ),
                    label: item.label,
                  );
                }
                return item;
              }).toList(),
            )
          : null,
    );
  }
}
