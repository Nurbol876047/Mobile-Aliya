import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../l10n/l10n.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/ai_card.dart';
import '../widgets/common.dart';
import 'plant_detail_screen.dart';

String categoryLabel(CatalogCategory c, {bool long = false}) => tr(switch (c) {
      CatalogCategory.redBook => long ? 'cat.redBookLong' : 'cat.redBook',
      CatalogCategory.native => long ? 'cat.nativeLong' : 'cat.native',
      CatalogCategory.indoor => long ? 'cat.indoorLong' : 'cat.indoor',
      CatalogCategory.garden => long ? 'cat.gardenLong' : 'cat.garden',
    });

/// Анықтамалық бөлек бет ретінде (басты беттен «Барлығы»).
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, this.initialCategory});
  final CatalogCategory? initialCategory;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('plants.tabCatalog'))),
        body: SafeArea(
          top: false,
          child: CatalogBody(initialCategory: initialCategory),
        ),
      );
}

/// Іздеу + санат сүзгісі + суретті тор.
class CatalogBody extends StatefulWidget {
  const CatalogBody({
    super.key,
    this.bottomPadding = 20,
    this.initialCategory,
  });
  final double bottomPadding;
  final CatalogCategory? initialCategory;

  @override
  State<CatalogBody> createState() => _CatalogBodyState();
}

class _CatalogBodyState extends State<CatalogBody> {
  String _q = '';
  late CatalogCategory? _cat = widget.initialCategory;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final items = catalog
        .where((c) => (_cat == null || c.category == _cat) && c.matches(_q))
        .toList();
    final muted = onSurfaceMuted(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverList.list(children: [
            Text(tr('cat.title'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(tr('cat.subtitle', {'n': catalog.length}),
                style: TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w700, color: muted)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: tr('cat.search'),
                      prefixIcon: const Icon(Icons.search, color: C.muted),
                    ),
                    onChanged: (v) => setState(() => _q = v),
                  ),
                ),
                const SizedBox(width: 10),
                ViewModeToggle(
                  gridView: s.gridView,
                  onChanged: s.setGridView,
                ),
              ],
            ),
            FilterChips(
              value: _cat?.name ?? 'all',
              items: {
                'all': tr('common.all'),
                for (final c in CatalogCategory.values)
                  c.name: categoryLabel(c),
              },
              onChanged: (v) => setState(() =>
                  _cat = v == 'all' ? null : CatalogCategory.values.byName(v)),
            ),
          ]),
        ),
        if (items.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
                child: EmptyBox(tr('cat.notFound'), icon: Icons.search_off)),
          )
        else if (s.gridView)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, widget.bottomPadding),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: .73,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => CatalogTile(items[i]),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, widget.bottomPadding),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => CatalogListTile(items[i]),
            ),
          ),
      ],
    );
  }
}

class CatalogTile extends StatelessWidget {
  const CatalogTile(this.plant, {super.key});
  final CatalogPlant plant;

  @override
  Widget build(BuildContext context) {
    final muted = onSurfaceMuted(context);
    final isRedBook = plant.category == CatalogCategory.redBook;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: isRedBook
              ? C.ruby.withValues(alpha: .45)
              : (Theme.of(context).brightness == Brightness.dark
                  ? C.lineDark
                  : C.line),
          width: isRedBook ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CatalogDetailScreen(plant: plant))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlantPhoto(
                      thumb: null,
                      seed: plant.id.hashCode,
                      asset: plant.image,
                      width: double.infinity,
                      height: double.infinity,
                      radius: 0),
                  if (isRedBook)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: C.ruby,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shield,
                            size: 13, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800)),
                  Text(plant.latin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: muted,
                          fontStyle: FontStyle.italic)),
                  const SizedBox(height: 6),
                  _CategoryChip(plant.category),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CatalogListTile extends StatelessWidget {
  const CatalogListTile(this.plant, {super.key});
  final CatalogPlant plant;

  @override
  Widget build(BuildContext context) {
    final muted = onSurfaceMuted(context);
    final isRedBook = plant.category == CatalogCategory.redBook;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: isRedBook
              ? C.ruby.withValues(alpha: .45)
              : (Theme.of(context).brightness == Brightness.dark
                  ? C.lineDark
                  : C.line),
          width: isRedBook ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CatalogDetailScreen(plant: plant))),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              PlantPhoto(
                thumb: null,
                seed: plant.id.hashCode,
                asset: plant.image,
                width: 86,
                height: 86,
                radius: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      plant.latin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: muted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _CategoryChip(plant.category),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.c);
  final CatalogCategory c;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg, icon) = switch (c) {
      CatalogCategory.redBook => (
          dark ? C.rubySoftDark : C.rubySoft,
          dark ? C.rubyInkDark : C.rubyInk,
          Icons.shield_outlined,
        ),
      CatalogCategory.native => (
          dark ? C.claySoftDark : C.claySoft,
          dark ? C.clayInkDark : C.clayInk,
          Icons.terrain_rounded,
        ),
      CatalogCategory.indoor => (
          dark ? C.greenSoftDark : C.greenSoft,
          dark ? C.textDark : C.greenInk,
          null,
        ),
      CatalogCategory.garden => (
          dark ? C.amberSoftDark : C.amberSoft,
          dark ? C.amberInkDark : C.amberInk,
          null,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11.5, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              categoryLabel(c),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 10.5, fontWeight: FontWeight.w800, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Анықтамалықтағы өсімдіктің толық беті.
class CatalogDetailScreen extends StatelessWidget {
  const CatalogDetailScreen({super.key, required this.plant});
  final CatalogPlant plant;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final mine = s.plantForCatalog(plant.id);
    final muted = onSurfaceMuted(context);
    final credit = plant.credit;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isRedBook = plant.category == CatalogCategory.redBook;

    return Scaffold(
      appBar: AppBar(title: Text(plant.title)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            PlantPhoto(
                thumb: null,
                seed: plant.id.hashCode,
                asset: plant.image,
                height: 260,
                radius: 28,
                width: double.infinity),
            if (credit != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  tr('cat.photo',
                      {'author': credit.author, 'license': credit.license}),
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: muted),
                ),
              ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plant.title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(plant.latin,
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: muted,
                            fontStyle: FontStyle.italic)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _CategoryChip(plant.category),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                            color: dark ? C.surface2Dark : C.surface2,
                            borderRadius: BorderRadius.circular(99)),
                        child: Text('${tr('cat.family')}: ${plant.family}',
                            style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: muted)),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
            if (isRedBook) ...[
              const SizedBox(height: 12),
              Card(
                color: dark ? C.rubySoftDark : C.rubySoft,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(color: C.ruby.withValues(alpha: .35)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.shield_rounded,
                          color: dark ? C.rubyInkDark : C.rubyInk, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('cat.redBookLong'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: dark ? C.rubyInkDark : C.rubyInk,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr('cat.redBookWarn'),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                height: 1.45,
                                color: dark ? C.rubyInkDark : C.rubyInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SectionTitle(tr('cat.about')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(plant.about,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.55)),
              ),
            ),
            SectionTitle(tr('cat.inKyzylorda')),
            Card(
              color: dark ? C.greenSoftDark : C.greenSoft,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined,
                        color: dark ? C.greenDarkTheme : C.greenInk, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(plant.localTip,
                          style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                              color: dark ? C.textDark : C.greenInk)),
                    ),
                  ],
                ),
              ),
            ),
            SectionTitle(tr('cat.care')),
            CareGrid(plant.care),
            SectionTitle(tr('cat.toxicity')),
            Card(
              color: dark ? C.amberSoftDark : C.amberSoft,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Icon(Icons.warning_amber_rounded,
                      color: dark ? C.amberInkDark : C.amberInk, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(plant.tox,
                          style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: dark ? C.amberInkDark : C.amberInk))),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            if (mine != null)
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PlantDetailScreen(plantId: mine.id))),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(tr('cat.alreadyMine')),
              )
            else
              FilledButton.icon(
                onPressed: () async {
                  final id = await context
                      .read<AppState>()
                      .addPlant(plant.title, plant.latin, '', catalogId: plant.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(tr('cat.added'))));
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PlantDetailScreen(plantId: id)));
                },
                icon: const Icon(Icons.add),
                label: Text(tr('cat.addToMine')),
              ),
          ],
        ),
      ),
    );
  }
}
