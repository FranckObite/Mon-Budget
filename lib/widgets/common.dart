import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';

/// White rounded card.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 20, this.color = AppColors.surface, this.onTap, this.onLongPress, this.border});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final content = Ink(
      // White cards get a light outline so they stand out on the near-white page.
      decoration: BoxDecoration(color: color, borderRadius: shape, border: border ?? (color == AppColors.surface ? Border.all(color: AppColors.hairline) : null)),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null && onLongPress == null) return Material(color: Colors.transparent, child: content);
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: shape, onTap: onTap, onLongPress: onLongPress, child: content),
    );
  }
}

/// Colored rounded square holding an icon.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.bg, required this.fg, this.size = 44, this.radius = 14, this.iconSize = 20});

  IconTile.category(Category c, {super.key, this.size = 44, this.radius = 14, this.iconSize = 20}) : icon = c.icon, bg = c.bg, fg = c.fg;

  final String icon;
  final Color bg;
  final Color fg;
  final double size;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
    alignment: Alignment.center,
    child: AppIcon(icon, size: iconSize, color: fg),
  );
}

/// Square icon button (44×44, radius 14) used in headers.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.bg = AppColors.surface,
    this.fg = AppColors.navy,
    this.badge = false,
    this.iconSize = 20,
    this.strokeWidth = 1.8,
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final bool badge;
  final double iconSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(icon, size: iconSize, color: fg, strokeWidth: strokeWidth),
                if (badge)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.badge,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sub-screen header: back button, centered title, optional trailing widget.
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title, this.trailing, this.onBack, this.closeIcon = false, this.backBg = AppColors.surface});

  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool closeIcon;
  final Color backBg;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SquareIconButton(
          icon: closeIcon ? AppIcons.close : AppIcons.chevronLeft,
          label: closeIcon ? context.l10n.close : context.l10n.back,
          bg: backBg,
          strokeWidth: 2,
          onTap: onBack ?? () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: ts(17, weight: FontWeight.w700),
          ),
        ),
        SizedBox(width: 44, child: trailing),
      ],
    );
  }
}

/// Large page title (Budgets, Épargne, Statistiques).
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(text, style: ts(28, weight: FontWeight.w800, letterSpacing: -0.5)),
      ),
      ?action,
    ],
  );
}

/// Rounded progress track.
class ProgressTrack extends StatelessWidget {
  const ProgressTrack({super.key, required this.value, required this.color, this.height = 8, this.trackColor = AppColors.track, this.marker});

  final double value;
  final Color color;
  final double height;
  final Color trackColor;

  /// Optional vertical marker position (0–1), e.g. "repère du jour".
  final double? marker;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        return SizedBox(
          height: marker == null ? height : height + 8,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: height,
                decoration: BoxDecoration(color: trackColor, borderRadius: BorderRadius.circular(999)),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: value.clamp(0, 1)),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => Container(
                  width: w * v,
                  height: height,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                ),
              ),
              if (marker != null)
                Positioned(
                  left: w * marker!.clamp(0, 1) - 1,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Pill-shaped toggle chip (filters, thresholds).
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap, this.leading, this.trailing, this.radius = 999, this.height = 40, this.activeColor = AppColors.navy});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;
  final double radius;
  final double height;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? activeColor : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: selected ? activeColor : AppColors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          onTap: onTap,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 6)],
                Text(
                  label,
                  style: ts(13, weight: FontWeight.w600, color: selected ? Colors.white : AppColors.slate, tabular: true),
                ),
                if (trailing != null) ...[const SizedBox(width: 6), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented control (Dépense/Revenu, Semaine/Mois/Année).
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.items, required this.value, required this.onChanged, this.bg = AppColors.fill, this.selectedColor = AppColors.navy});

  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;
  final Color bg;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          for (final (v, label) in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Semantics(
                  button: true,
                  selected: v == value,
                  child: GestureDetector(
                    onTap: () => onChanged(v),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: v == value ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: v == value ? const [BoxShadow(color: Color(0x1F0F1B2D), blurRadius: 3, offset: Offset(0, 1))] : null,
                      ),
                      child: Text(
                        label,
                        style: ts(14, weight: FontWeight.w700, color: v == value ? selectedColor : AppColors.muted),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// iOS-like switch from the mockups (52×32, teal when on).
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 52,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: value ? AppColors.teal : AppColors.chartIdle, borderRadius: BorderRadius.circular(999)),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x330F1B2D), blurRadius: 3, offset: Offset(0, 1))],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary full-width button (52 px, navy).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap, this.icon, this.leading, this.color = AppColors.navy, this.fg = Colors.white, this.outlined = false});

  final String label;
  final VoidCallback? onTap;
  final String? icon;

  /// Custom widget before the label (logo, spinner); replaces [icon].
  final Widget? leading;
  final Color color;
  final Color fg;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: outlined ? AppColors.surface : (enabled ? color : color.withValues(alpha: 0.4)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: outlined ? const BorderSide(color: AppColors.border) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)] else if (icon != null) ...[AppIcon(icon!, size: 20, color: fg, strokeWidth: 2.2), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: ts(16, weight: FontWeight.w700, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Amount with its currency symbol in a smaller size: "12 500 FCFA", "$12.50".
class Amount extends StatelessWidget {
  const Amount(this.value, {super.key, required this.size, this.unitSize, this.color = AppColors.ink, this.weight = FontWeight.w800, this.letterSpacing = 0});

  final String value;
  final double size;
  final double? unitSize;
  final Color color;
  final FontWeight weight;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    final valueStyle = ts(size, weight: weight, color: color, letterSpacing: letterSpacing, tabular: true, height: 1.1);
    final unitStyle = ts(unitSize ?? size / 2, weight: FontWeight.w700, color: color, tabular: true);
    final c = AppFormat.currency;
    final List<TextSpan> spans;
    if (AppFormat.fr || !c.prefixEn) {
      spans = [TextSpan(text: value, style: valueStyle), TextSpan(text: '\u00A0${c.symbol}', style: unitStyle)];
    } else {
      final signed = value.startsWith(minus) || value.startsWith('+');
      spans = [
        if (signed) TextSpan(text: value[0], style: valueStyle),
        TextSpan(text: c.symbol, style: unitStyle),
        TextSpan(text: signed ? value.substring(1) : value, style: valueStyle),
      ];
    }
    return Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      softWrap: false,
    );
  }
}

/// One operation row (icon, label, category line, amount).
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
    this.pending = false,
    this.iconSize = 44,
    this.compact = false,
  });

  final IconTile icon;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;
  final bool pending;
  final double iconSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: compact ? 0 : 4),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(compact ? 14 : 15, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(12, color: AppColors.muted),
                ),
                if (pending) ...[const SizedBox(height: 4), const PendingBadge()],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: ts(compact ? 14 : 15, weight: FontWeight.w700, color: amountColor, tabular: true),
          ),
        ],
      ),
    );
  }
}

class PendingBadge extends StatelessWidget {
  const PendingBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: const Color(0xFFFFF1DC), borderRadius: BorderRadius.circular(999)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppIcon(AppIcons.cloudWarn, size: 12, color: Color(0xFF7A3E05), strokeWidth: 2),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            context.l10n.pendingSync,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(11, weight: FontWeight.w600, color: const Color(0xFF7A3E05)),
          ),
        ),
      ],
    ),
  );
}

/// Light teal "insight" panel with a bulb icon.
class InsightCard extends StatelessWidget {
  const InsightCard(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(20)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IconTile(icon: AppIcons.bulb, bg: Colors.white, fg: AppColors.teal, size: 36, radius: 12, iconSize: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: ts(14, color: AppColors.tealInk, height: 1.45)),
        ),
      ],
    ),
  );
}

/// Card-like link row with chevron (e.g. "Bilan d’octobre disponible").
class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.bg = AppColors.surface,
    this.titleColor = AppColors.ink,
    this.subtitleColor = AppColors.muted,
    this.chevronColor = AppColors.muted,
  });

  final IconTile icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color bg;
  final Color titleColor;
  final Color subtitleColor;
  final Color chevronColor;

  @override
  Widget build(BuildContext context) => AppCard(
    color: bg,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        icon,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ts(14, weight: FontWeight.w700, color: titleColor),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: ts(12, color: subtitleColor, tabular: true)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        AppIcon(AppIcons.chevronRight, size: 18, color: chevronColor, strokeWidth: 2),
      ],
    ),
  );
}

Color levelColor(BudgetLevel level) => switch (level) {
  BudgetLevel.over => AppColors.over,
  BudgetLevel.warn90 => AppColors.warn90,
  BudgetLevel.warn70 => AppColors.warn70,
  BudgetLevel.fixedPaid => AppColors.fixed,
  BudgetLevel.ok => AppColors.ok,
  BudgetLevel.savingOnTrack => AppColors.teal,
  BudgetLevel.savingDone => AppColors.positive,
};

Color levelTextColor(BudgetLevel level) => switch (level) {
  BudgetLevel.over => AppColors.negative,
  BudgetLevel.warn90 => AppColors.warn90Text,
  BudgetLevel.warn70 => AppColors.warn70Text,
  BudgetLevel.fixedPaid => AppColors.muted,
  BudgetLevel.ok => AppColors.okText,
  BudgetLevel.savingOnTrack => AppColors.teal,
  BudgetLevel.savingDone => AppColors.okText,
};

/// Scrollable page body with the mockup paddings.
class PageScroll extends StatelessWidget {
  const PageScroll({super.key, required this.children, this.header = const [], this.gap = 16, this.bottom = 32});
  final List<Widget> children;

  /// Blocks that stay in place at the top (title bar, summary card…); only
  /// [children] scroll, below them.
  final List<Widget> header;
  final double gap;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final list = ListView.separated(
      padding: EdgeInsets.fromLTRB(20, header.isEmpty ? 12 : gap, 20, bottom),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (_, i) => children[i],
    );
    if (header.isEmpty) return SafeArea(bottom: false, child: list);
    return SafeArea(
      bottom: false,
      child: FixedHeader(
        header: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, h) in header.indexed) ...[if (i > 0) SizedBox(height: gap), h],
            ],
          ),
        ),
        body: list,
      ),
    );
  }
}

/// A fixed [header] above a scrolling [body]. A thin line appears under the
/// header once the body is scrolled, so the content visibly passes beneath it.
class FixedHeader extends StatefulWidget {
  const FixedHeader({super.key, required this.header, required this.body});
  final Widget header;
  final Widget body;

  @override
  State<FixedHeader> createState() => _FixedHeaderState();
}

class _FixedHeaderState extends State<FixedHeader> {
  bool _scrolled = false;

  /// Below this height (small phone, keyboard open) the header scrolls away
  /// with the content, so the list always keeps room.
  static const minHeight = 560.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxHeight < minHeight) {
          return NestedScrollView(headerSliverBuilder: (_, _) => [SliverToBoxAdapter(child: widget.header)], body: widget.body);
        }
        return _fixed();
      },
    );
  }

  Widget _fixed() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.header,
        Expanded(
          child: Stack(
            children: [
              NotificationListener<ScrollUpdateNotification>(
                onNotification: (n) {
                  final scrolled = n.depth == 0 && n.metrics.axis == Axis.vertical && n.metrics.pixels > 0;
                  if (n.depth == 0 && n.metrics.axis == Axis.vertical && scrolled != _scrolled) setState(() => _scrolled = scrolled);
                  return false;
                },
                child: widget.body,
              ),
              // Soft shadow under the header while content scrolls beneath it.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _scrolled ? 1 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.ink.withValues(alpha: 0.06), AppColors.ink.withValues(alpha: 0)]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Text field look of the sign-in mockup (filled, 12 px radius, teal focus).
InputDecoration fieldDecoration(String hint, {Widget? suffix, String? suffixText}) => InputDecoration(
  hintText: hint,
  hintStyle: ts(15, color: const Color(0xFF7A8799)),
  filled: true,
  fillColor: AppColors.fill,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  suffixIcon: suffix,
  suffixText: suffixText,
  suffixStyle: ts(13, weight: FontWeight.w600, color: AppColors.muted),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.negative),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.negative, width: 1.5),
  ),
);

/// Small grey label above a form field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: ts(13, weight: FontWeight.w600, color: AppColors.slate),
    ),
  );
}

/// Asks for an amount; resolves to it (0 when the field is left empty), or
/// null when cancelled.
Future<int?> showAmountDialog(BuildContext context, {required String title, int initial = 0, String? message, String? confirmLabel, int? max}) =>
    showDialog<int>(context: context, builder: (_) => AmountDialog(title: title, initial: initial, message: message, confirmLabel: confirmLabel, max: max));

/// Amount entry dialog. It owns its [TextEditingController] so the controller
/// is disposed only once the dialog has fully closed (after its exit
/// animation), never while the field is still on screen.
class AmountDialog extends StatefulWidget {
  const AmountDialog({super.key, required this.title, required this.initial, this.message, this.confirmLabel, this.max});

  final String title;
  final int initial;

  /// Optional explanation above the field.
  final String? message;
  final String? confirmLabel;

  /// Largest accepted amount (an error is shown above it).
  final int? max;

  @override
  State<AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<AmountDialog> {
  String? _error;
  late final _c = TextEditingController(text: widget.initial == 0 ? '' : '${Money.toMajor(widget.initial)}'.replaceAll('.', decimalSeparator));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() {
    final v = parseAmount(_c.text) ?? 0;
    final max = widget.max;
    if (max != null && v > max) return setState(() => _error = context.l10n.amountTooHigh(money(max)));
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(widget.title, style: ts(17, weight: FontWeight.w700)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!, style: ts(14, color: AppColors.slate, height: 1.45)),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _c,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(decimal: AppFormat.currency.decimals > 0),
            style: ts(18, weight: FontWeight.w700, tabular: true),
            onSubmitted: (_) => _done(),
            decoration: fieldDecoration('0', suffixText: AppFormat.currency.symbol).copyWith(errorText: _error),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel, style: ts(14, weight: FontWeight.w600, color: AppColors.slate)),
        ),
        TextButton(
          onPressed: _done,
          child: Text(widget.confirmLabel ?? context.l10n.validate, style: ts(14, weight: FontWeight.w700, color: AppColors.teal)),
        ),
      ],
    );
  }
}
