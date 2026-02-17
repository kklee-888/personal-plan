import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../models/receipt_item_model.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../services/extraction_service.dart';
import '../utils/date_formatter.dart';

class ReceiptEditorScreen extends StatefulWidget {
  final ParsedReceipt parsedReceipt;

  const ReceiptEditorScreen({super.key, required this.parsedReceipt});

  @override
  State<ReceiptEditorScreen> createState() => _ReceiptEditorScreenState();
}

class _ReceiptEditorScreenState extends State<ReceiptEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _shopNameController;
  late TextEditingController _addressController;
  late DateTime _selectedDate;
  late List<ReceiptItemModel> _items;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _shopNameController =
        TextEditingController(text: widget.parsedReceipt.shopName);
    _addressController =
        TextEditingController(text: widget.parsedReceipt.address);
    _selectedDate = widget.parsedReceipt.date ?? DateTime.now();
    _items = List.from(widget.parsedReceipt.items);
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  double get _totalAmount => _items.fold(0, (sum, item) => sum + item.total);

  void _addItem() {
    setState(() {
      _items.add(ReceiptItemModel(
        name: 'New Item',
        quantity: 1,
        pricePerUnit: 0,
        total: 0,
      ));
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Receipt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveTransaction,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Shop Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _shopNameController,
                      decoration: const InputDecoration(labelText: 'Shop Name'),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter shop name' : null,
                    ),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(labelText: 'Address'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Date'),
                      subtitle: Text(DateFormatter.formatDate(_selectedDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) setState(() => _selectedDate = date);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category Selection
            Text('Category', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              hint: const Text('Select Category'),
              items: categoryProvider.categories.map((c) {
                return DropdownMenuItem(value: c.name, child: Text(c.name));
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
              validator: (val) => val == null ? 'Select category' : null,
            ),
            const SizedBox(height: 16),

            // Line Items
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Items', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue),
                    onPressed: _addItem),
              ],
            ),
            ..._items.asMap().entries.map((entry) {
              int idx = entry.key;
              ReceiptItemModel item = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              initialValue: item.name,
                              decoration:
                                  const InputDecoration(labelText: 'Item'),
                              onChanged: (val) =>
                                  _items[idx] = _items[idx].copyWith(name: val),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red, size: 20),
                            onPressed: () => _removeItem(idx),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: item.quantity.toString(),
                              decoration:
                                  const InputDecoration(labelText: 'Qty'),
                              keyboardType: TextInputType.number,
                              onChanged: (val) {
                                double qty = double.tryParse(val) ?? 0;
                                setState(() {
                                  _items[idx] = _items[idx].copyWith(
                                    quantity: qty,
                                    total: qty * _items[idx].pricePerUnit,
                                  );
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: item.pricePerUnit.toString(),
                              decoration:
                                  const InputDecoration(labelText: 'Price'),
                              keyboardType: TextInputType.number,
                              onChanged: (val) {
                                double price = double.tryParse(val) ?? 0;
                                setState(() {
                                  _items[idx] = _items[idx].copyWith(
                                    pricePerUnit: price,
                                    total: _items[idx].quantity * price,
                                  );
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              key: Key('total_$idx'),
                              initialValue: item.total.toStringAsFixed(2),
                              decoration:
                                  const InputDecoration(labelText: 'Total'),
                              readOnly: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('\$${_totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final transaction = TransactionModel(
      amount: _totalAmount,
      category: _selectedCategory!,
      date: _selectedDate,
      description: 'Receipt from ${_shopNameController.text}',
      type: 'expense',
      shopName: _shopNameController.text,
      address: _addressController.text,
      items: _items,
    );

    await Provider.of<TransactionProvider>(context, listen: false)
        .addTransaction(transaction);

    if (mounted) {
      Navigator.pop(context); // Pop editor
      Navigator.pop(context); // Pop add transaction screen or goes back
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction saved successfully')));
    }
  }
}
