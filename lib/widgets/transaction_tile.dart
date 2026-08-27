import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

/// عنصر يمثل حركة واحدة (صادر/وارد) داخل قائمة الحركات
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIn = transaction.type == TransactionType.inType;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isIn ? Colors.green.shade50 : Colors.red.shade50,
        child: Icon(
          isIn ? Icons.arrow_downward : Icons.arrow_upward,
          color: isIn ? Colors.green : Colors.red,
        ),
      ),
      title: Text(transaction.productName ?? 'منتج غير معروف'),
      subtitle: Text(
        DateFormat('yyyy/MM/dd - HH:mm').format(transaction.createdAt),
      ),
      trailing: Text(
        '${isIn ? "+" : "-"}${transaction.quantity}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: isIn ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
