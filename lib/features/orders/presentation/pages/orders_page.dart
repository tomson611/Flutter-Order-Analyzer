import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert';
import '../../domain/entities/order_analysis.dart';
import '../../domain/entities/order_item.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../helpers/export_helper_stub.dart'
    if (dart.library.html) '../helpers/export_helper_web.dart';

class OrdersPage extends StatefulWidget {
  final OrderBloc orderBloc;

  const OrdersPage({super.key, required this.orderBloc});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Analysis'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputSection(),
            const SizedBox(height: 16),
            Expanded(child: _buildResultsSection()),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return StreamBuilder<OrderState>(
      stream: widget.orderBloc.state,
      builder: (context, snapshot) {
        final isAnalyzing = snapshot.data is OrderAnalyzing;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Paste Order Text:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _textController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Paste your order text here...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isAnalyzing
                            ? null
                            : () {
                                final text = _textController.text.trim();
                                if (text.isNotEmpty) {
                                  widget.orderBloc.add.add(AnalyzeOrderText(text));
                                }
                              },
                        child: Text(isAnalyzing ? 'Analyzing…' : 'Analyze Order'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        _textController.clear();
                        widget.orderBloc.add.add(ClearAnalysis());
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultsSection() {
    return StreamBuilder<OrderState>(
      stream: widget.orderBloc.state,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final state = snapshot.data!;
          
          if (state is OrderAnalyzing) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing order with AI...'),
                ],
              ),
            );
          }
          
          if (state is OrderError) {
            return Center(
              child: Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${state.message}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          
          if (state is OrderAnalyzed) {
            return _buildAnalysisResults(state.analysis);
          }
        }
        
        return const Center(
          child: Text(
            'Paste your order text above and click "Analyze Order" to get started.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        );
      },
    );
  }

  Widget _buildAnalysisResults(OrderAnalysis analysis) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(analysis),
          const SizedBox(height: 16),
          _buildItemsTable(analysis),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(OrderAnalysis analysis) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () => _exportToJson(analysis),
                  icon: const Icon(Icons.download),
                  label: const Text('Export JSON'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Total Items: ${analysis.items.length}'),
            Text('Matched Items: ${analysis.matchedItems.length}'),
            Text('Unmatched Items: ${analysis.unmatchedItems.length}'),
            const SizedBox(height: 8),
            Text(
              'Total Amount: \$${analysis.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsTable(OrderAnalysis analysis) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(),
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2),
              },
              children: [
                const TableRow(
                  decoration: BoxDecoration(color: Colors.grey),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Product Name', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Unit Price', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                ...analysis.items.map((item) => _buildTableRow(item)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildTableRow(OrderItem item) {
    final isMatched = item.isMatched;
    final backgroundColor = isMatched ? Colors.green.shade50 : Colors.red.shade50;
    
    return TableRow(
      decoration: BoxDecoration(color: backgroundColor),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.matchedProductTitle ?? item.name),
              if (!isMatched)
                const Text(
                  'NIEDOPASOWANE',
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(item.quantity.toString()),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            isMatched ? '\$${item.unitPrice!.toStringAsFixed(2)}' : '-',
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            isMatched ? '\$${item.totalPrice.toStringAsFixed(2)}' : '-',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  void _exportToJson(OrderAnalysis analysis) async {
    try {
      // Convert to JSON
      final jsonData = analysis.toJson();
      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
      
      if (kIsWeb) {
        // Web-specific export using helper
        await exportToJsonFile(jsonData);
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order analysis exported successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Mobile/Desktop - show the JSON in a dialog
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Export JSON'),
              content: SingleChildScrollView(
                child: SelectableText(jsonString),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    widget.orderBloc.dispose();
    super.dispose();
  }
}