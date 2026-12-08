import 'package:flutter/material.dart';

import '../../domain/kayit.dart';
import '../../state/bulten_denetleyici.dart';
import '../../state/duyuru_denetleyici.dart';
import '../../state/kur_denetleyici.dart';
import '../../state/takip_denetleyici.dart';
import '../../state/yedek_denetleyici.dart';
import '../theme.dart';
import 'arsiv.dart';
import 'bugunun_gundemi.dart';
import 'daha_tab.dart';
import 'duyurular_ekrani.dart';
import 'ozet_tab.dart';
import 'takip_listem_ekrani.dart';

/// Alt menülü ana kabuk: Özet · Piyasalar · Haberler · Arşiv · Daha.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.kurlar,
    required this.takip,
    required this.duyurular,
    required this.bulten,
    required this.yedek,
    this.now,
  });

  final KurDenetleyici kurlar;
  final TakipDenetleyici takip;
  final DuyuruDenetleyici duyurular;
  final BultenDenetleyici bulten;
  final YedekDenetleyici yedek;
  final DateTime? now;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _Tab {
  const _Tab(this.label, this.icon, this.soon);
  final String label;
  final IconData icon;

  /// İskelette henüz içeriği olmayan sekmenin açıklaması.
  final String soon;
}

const _tabs = [
  _Tab('Özet', Icons.home_outlined, ''),
  _Tab(
    'Piyasalar',
    Icons.show_chart,
    'Kurlar ve piyasa tabloları burada olacak.',
  ),
  _Tab(
    'Haberler',
    Icons.article_outlined,
    "Merkez bankası duyuruları şimdilik Özet'teki Duyurular kartında.",
  ),
  _Tab('Arşiv', Icons.inventory_2_outlined, ''),
  _Tab('Daha', Icons.more_horiz, ''),
];

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  /// Takip listesi ekranı Özet'ten açılır; alt menü onda da görünür.
  /// Başka bir sekmeye dokunulunca ekran kapanır ve o sekme açılır.
  void _takipAc() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => TakipListemEkrani(
          takip: widget.takip,
          kurlar: widget.kurlar,
          now: widget.now,
          altMenu: _BottomBar(
            index: 0,
            onTap: (i) {
              Navigator.of(routeContext).pop();
              setState(() => index = i);
            },
          ),
        ),
      ),
    );
  }

  /// Duyurular ekranı da Özet'ten açılır; alt menü onda da görünür.
  void _duyurularAc() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => DuyurularEkrani(
          duyurular: widget.duyurular,
          altMenu: _BottomBar(
            index: 0,
            onTap: (i) {
              Navigator.of(routeContext).pop();
              setState(() => index = i);
            },
          ),
        ),
      ),
    );
  }

  /// Alt menüsüyle birlikte bir ekran açar. Alt menüden başka bir sekmeye
  /// dokunulunca ekran kapanır ve o sekme açılır.
  void _ac(int sekme, Widget Function(Widget altMenu) ekran) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ekran(
          _BottomBar(
            index: sekme,
            onTap: (i) {
              Navigator.of(routeContext).popUntil((r) => r.isFirst);
              setState(() => index = i);
            },
          ),
        ),
      ),
    );
  }

  void _bultenAc() => _ac(
    0,
    (altMenu) => BugununGundemiEkrani(
      bulten: widget.bulten,
      kurlar: widget.kurlar,
      duyurular: widget.duyurular,
      now: widget.now,
      altMenu: altMenu,
    ),
  );

  void _arsivGunAc(GunlukBulten gun) =>
      _ac(3, (altMenu) => ArsivGunEkrani(gun: gun, altMenu: altMenu));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          OzetTab(
            kurlar: widget.kurlar,
            takip: widget.takip,
            duyurular: widget.duyurular,
            onTakipAc: _takipAc,
            onDuyurularAc: _duyurularAc,
            bulten: widget.bulten,
            onBultenAc: _bultenAc,
            now: widget.now,
          ),
          _SoonTab(tab: _tabs[1]),
          _SoonTab(tab: _tabs[2]),
          ArsivTab(
            bulten: widget.bulten,
            onGunAc: _arsivGunAc,
            onBugunAc: _bultenAc,
          ),
          DahaTab(yedek: widget.yedek),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        index: index,
        onTap: (i) => setState(() => index = i),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Af.card,
        border: Border(top: BorderSide(color: Af.navLine)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: _NavItem(
                    key: ValueKey('nav-${_tabs[i].label}'),
                    tab: _tabs[i],
                    selected: i == index,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Af.ink : Af.text2;
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(tab.icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoonTab extends StatelessWidget {
  const _SoonTab({required this.tab});

  final _Tab tab;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tab.label, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tab.icon, size: 40, color: Af.text2),
                    const SizedBox(height: 12),
                    Text(
                      'Yakında',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tab.soon,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
