import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../models/payroll.dart';
import '../providers/portal_provider.dart';

class PayrollScreen extends StatelessWidget {
  const PayrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final payroll = context.watch<PortalProvider>().payrollSummary;
    final isApproved = payroll != null && payroll.isApproved;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('المالية'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: !isApproved
            ? _PendingPayroll(payroll: payroll)
            : _PayrollDetails(payroll: payroll!),
      ),
    );
  }
}

class _PayrollDetails extends StatelessWidget {
  final PayrollSummary payroll;

  const _PayrollDetails({required this.payroll});

  @override
  Widget build(BuildContext context) {
    final approvedAt = payroll.approvedAt;
    final approvalDate = approvedAt == null
        ? null
        : '${approvedAt.day.toString().padLeft(2, '0')}/${approvedAt.month.toString().padLeft(2, '0')}/${approvedAt.year}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // البطاقة الرئيسية للراتب المعتمد
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF065F46), Color(0xFF0D9488)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF059669).withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'صافي الراتب المعتمد',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'معتمد رسمياً',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${_formatCurrency(payroll.netSalary)} د.ل',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'مسير راتب ${payroll.payPeriod}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (approvalDate != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.event_available_rounded,
                      color: Colors.white60,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'تاريخ اعتماد الصرف: $approvalDate',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // بطاقة معلومات الصرف المصرفي
        if (payroll.paymentMethod != null && payroll.paymentMethod!.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _surfaceDecoration,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Color(0xFF0D9488),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'طريقة الصرف المعتمدة',
                        style: TextStyle(
                          color: AppTheme.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        payroll.paymentMethod ?? 'تحويل مصرفي',
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (payroll.bankName != null && payroll.bankName!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'المصرف: ${payroll.bankName} ${payroll.accountNumber != null && payroll.accountNumber!.isNotEmpty ? "- حساب رقم: ${payroll.accountNumber}" : ""}',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'جاهز للصرف',
                    style: TextStyle(
                      color: Color(0xFF065F46),
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        // ملخص الاستقطاعات والبدلات
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'الراتب الأساسي',
                amount: payroll.baseSalary,
                icon: Icons.payments_outlined,
                color: const Color(0xFF0D4C6A),
                prefix: '',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'إجمالي الخصميات',
                amount: payroll.totalDeductions,
                icon: Icons.trending_down_rounded,
                color: AppTheme.danger,
                prefix: '-',
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),
        const Text(
          'تفاصيل ومفردات الراتب',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _surfaceDecoration,
          child: Column(
            children: [
              _PayrollLine(
                label: 'المرتب الأساسي',
                amount: payroll.baseSalary,
              ),
              if (payroll.allowances.isNotEmpty) ...[
                const Divider(height: 1, color: Color(0xFFECE6DE)),
                for (final item in payroll.allowances)
                  _PayrollLine(
                    label: item.title,
                    amount: item.amount,
                    color: const Color(0xFF059669),
                    prefix: '+',
                  ),
              ],
            ],
          ),
        ),

        if (payroll.deductions.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'الاستقطاعات والخصميات',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          _PayrollItems(
            items: payroll.deductions,
            color: AppTheme.danger,
            prefix: '-',
          ),
        ],

        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: _PayrollLine(
            label: 'صافي الراتب المستحق',
            amount: payroll.netSalary,
            emphasized: true,
            color: const Color(0xFF166534),
          ),
        ),
      ],
    );
  }
}

class _PayrollItems extends StatelessWidget {
  final List<PayrollLineItem> items;
  final Color color;
  final String prefix;

  const _PayrollItems({
    required this.items,
    required this.color,
    required this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _surfaceDecoration,
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            _PayrollLine(
              label: items[index].title,
              amount: items[index].amount,
              color: color,
              prefix: prefix,
            ),
            if (index < items.length - 1)
              const Divider(height: 1, color: Color(0xFFECE6DE)),
          ],
        ],
      ),
    );
  }
}

class _PayrollLine extends StatelessWidget {
  final String label;
  final double amount;
  final Color? color;
  final String prefix;
  final bool emphasized;

  const _PayrollLine({
    required this.label,
    required this.amount,
    this.color,
    this.prefix = '',
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: emphasized ? AppTheme.ink : AppTheme.muted,
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$prefix${_formatCurrency(amount)} د.ل',
            style: TextStyle(
              color: color ?? AppTheme.ink,
              fontWeight: FontWeight.w800,
              fontSize: emphasized ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;
  final String prefix;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _surfaceDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '$prefix${_formatCurrency(amount)} د.ل',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingPayroll extends StatelessWidget {
  final PayrollSummary? payroll;

  const _PendingPayroll({this.payroll});

  @override
  Widget build(BuildContext context) {
    final period = payroll?.payPeriod;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: _surfaceDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFCD34D),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: Color(0xFFD97706),
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'الراتب قيد المعالجة والاعتماد',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                ),
              ),
              if (period != null && period.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'كشف شهر: $period',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB45309),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'كشف الرواتب قيد المراجعة والتدقيق لدى الإدارة المالية.\nستظهر كافة البيانات المالية ومفردات الراتب وصافي المبلغ المحول هنا فور اعتماد الكشف رسمياً والصرف.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.muted,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      color: Color(0xFFD97706),
                      size: 15,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'بانتظار الاعتماد المالي',
                      style: TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _surfaceDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: const Color(0xFFECE6DE)),
);

String _formatCurrency(double amount) =>
    NumberFormat('#,##0.00', 'en').format(amount);
