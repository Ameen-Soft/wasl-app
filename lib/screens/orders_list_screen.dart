import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../services/orders_repository.dart';
import '../theme/app_palette.dart';
import '../theme/theme_controller.dart';
import '../widgets/offline_banner.dart';
import '../widgets/order_card.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_switch_button.dart';
import 'order_details_screen.dart';

/// الشاشة الأولى: عرض قائمة الطلبات مع دعم التحديث بالسحب ووضع عدم الاتصال
class OrdersListScreen extends StatefulWidget {
  final ThemeController themeController;
  final OrdersRepository? repository;

  const OrdersListScreen({
    super.key,
    required this.themeController,
    this.repository,
  });

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  late final OrdersRepository _repository;
  late final bool _ownsRepository;

  bool _isLoading = true;
  bool _isOffline = false;
  DateTime? _lastSyncedAt;
  String? _errorMessage;
  List<OrderModel> _orders = const [];

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? OrdersRepository();
    _loadInitialOrders();
  }

  @override
  void dispose() {
    if (_ownsRepository) {
      _repository.dispose();
    }
    super.dispose();
  }

  /// تحميل الطلبات عند فتح الشاشة أو عند الضغط على "إعادة المحاولة"
  Future<void> _loadInitialOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _repository.fetchOrders();
      if (!mounted) return;
      setState(() {
        _orders = result.orders;
        _isOffline = result.isOffline;
        _lastSyncedAt = result.lastSyncedAt;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  /// تحديث القائمة عبر السحب للأسفل (Pull-to-Refresh)
  Future<void> _handleRefresh() async {
    try {
      final result = await _repository.fetchOrders();
      if (!mounted) return;
      setState(() {
        _orders = result.orders;
        _isOffline = result.isOffline;
        _lastSyncedAt = result.lastSyncedAt;
        _errorMessage = null;
      });

      if (result.isOffline) {
        _showInfoSnackBar(
          'تعذر الاتصال بالإنترنت — يتم عرض آخر بيانات محفوظة',
        );
      }
    } catch (e) {
      if (!mounted) return;
      if (_orders.isEmpty) {
        setState(() {
          _errorMessage = e.toString();
        });
      } else {
        _showInfoSnackBar('تعذر تحديث البيانات، تأكد من اتصالك بالإنترنت');
      }
    }
  }

  /// إظهار تنبيه لطيف أسفل الشاشة عند محاولة التحديث بدون إنترنت
  void _showInfoSnackBar(String message) {
    final palette = context.palette;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// الانتقال السلس إلى شاشة تفاصيل الطلب
  void _openOrderDetails(OrderModel order) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, animation, secondaryAnimation) =>
            OrderDetailsScreen(order: order),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          final slide = Tween<Offset>(
            begin: const Offset(-0.08, 0),
            end: Offset.zero,
          ).animate(curved);

          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: slide,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('وين طلبي؟'),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: ThemeSwitchButton(controller: widget.themeController),
          ),
        ],
      ),
      body: _buildBody(palette),
    );
  }

  /// بناء جسم الشاشة حسب الحالة الحالية (تحميل / خطأ / قائمة جاهزة)
  Widget _buildBody(AppPalette palette) {
    if (_isLoading) {
      return const LoadingStateView();
    }

    if (_errorMessage != null) {
      return ErrorStateView(
        message: _errorMessage!,
        onRetry: _loadInitialOrders,
      );
    }

    return Column(
      children: [
        OfflineBanner(
          isOffline: _isOffline,
          lastSyncedAt: _lastSyncedAt,
        ),
        Expanded(
          child: RefreshIndicator(
            color: palette.primary,
            backgroundColor: palette.cardSurface,
            onRefresh: _handleRefresh,
            child: _orders.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 80),
                      EmptyStateView(onRefresh: _handleRefresh),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 6, bottom: 24),
                    itemCount: _orders.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'طلباتك (${_orders.length})',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary.withAlpha(190),
                                ),
                              ),
                              Text(
                                'اسحب للتحديث',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: palette.textPrimary.withAlpha(135),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final order = _orders[index - 1];
                      return OrderCard(
                        order: order,
                        onTap: () => _openOrderDetails(order),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
