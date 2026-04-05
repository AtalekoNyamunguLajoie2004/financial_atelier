import 'package:flutter/material.dart';

void main() {
  runApp(const FinancialAtelierApp());
}

class FinancialAtelierApp extends StatelessWidget {
  const FinancialAtelierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Financial Atelier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A2E6E)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AmortissementPage(),
    );
  }
}

class AmortissementRow {
  final String year;
  final double base;
  final double amortissement;
  final double vnc;

  AmortissementRow({
    required this.year,
    required this.base,
    required this.amortissement,
    required this.vnc,
  });
}

class AmortissementPage extends StatefulWidget {
  const AmortissementPage({super.key});

  @override
  State<AmortissementPage> createState() => _AmortissementPageState();
}

class _AmortissementPageState extends State<AmortissementPage> {
  final TextEditingController _baseController = TextEditingController();
  final TextEditingController _annuitesController = TextEditingController();

  List<AmortissementRow> _rows = [];
  double? _taux;
  String? _errorMessage;

  static const Color navyBlue = Color(0xFF1A2E6E);
  static const Color greenAccent = Color(0xFF2FD6A4);
  static const Color lightBg = Color(0xFFF5F6FA);

  void _calculer() {
    setState(() {
      _errorMessage = null;
    });

    final baseText = _baseController.text.trim();
    final annuitesText = _annuitesController.text.trim();

    if (baseText.isEmpty || annuitesText.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez remplir tous les champs.';
        _rows = [];
        _taux = null;
      });
      return;
    }

    final double? baseVal = double.tryParse(baseText);
    final int? annuitesVal = int.tryParse(annuitesText);

    if (baseVal == null || annuitesVal == null) {
      setState(() {
        _errorMessage =
            'Les champs doivent contenir des valeurs numériques valides.';
        _rows = [];
        _taux = null;
      });
      return;
    }

    if (baseVal <= 0 || annuitesVal <= 0) {
      setState(() {
        _errorMessage = 'Les valeurs doivent être supérieures à zéro.';
        _rows = [];
        _taux = null;
      });
      return;
    }

    final double t = 100 / annuitesVal;
    final double amort = baseVal * (t / 100);

    final List<AmortissementRow> newRows = [];
    double currentVnc = baseVal;

    for (int i = 0; i < annuitesVal; i++) {
      final double vnc = currentVnc - amort;
      newRows.add(
        AmortissementRow(
          year: i == 0 ? 'N' : 'N+$i',
          base: baseVal,
          amortissement: amort,
          vnc: vnc.abs() < 0.01 ? 0 : vnc,
        ),
      );
      currentVnc = vnc;
    }

    setState(() {
      _taux = t;
      _rows = newRows;
    });
  }

  String _formatNumber(double n) {
    if (n == n.truncateToDouble()) {
      return n
          .toStringAsFixed(0)
          .replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]} ',
          );
    }
    return n
        .toStringAsFixed(2)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]} ',
        );
  }

  @override
  void dispose() {
    _baseController.dispose();
    _annuitesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Row(
          children: [
            Icon(Icons.account_balance, color: navyBlue, size: 20),
            SizedBox(width: 8),
            Text(
              'Financial Atelier',
              style: TextStyle(
                color: navyBlue,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            const Text(
              'Calcul\nAmortissement',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: navyBlue,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: greenAccent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Carte formulaire
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BASE AMORTISSABLE (€)',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8A94A6),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _baseController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: '50 000',
                      hintStyle: const TextStyle(color: Color(0xFFB0B8C8)),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: navyBlue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "NOMBRE D'ANNUITÉS",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8A94A6),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _annuitesController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: '5',
                      hintStyle: const TextStyle(color: Color(0xFFB0B8C8)),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: navyBlue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Message d'erreur
                  if (_errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEF9A9A)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Color(0xFFC62828),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Color(0xFFC62828),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Bouton Calculer
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _calculer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navyBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Calculer',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Tableau de résultats
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tableau de résultats',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: navyBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // En-tête du tableau
                  Table(
                    columnWidths: const {
                      0: FlexColumnWidth(1),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(2),
                      3: FlexColumnWidth(2),
                    },
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        children: [
                          _buildHeaderCell('ANNÉE'),
                          _buildHeaderCell('BASE'),
                          _buildHeaderCell('AMORT.'),
                          _buildHeaderCell('VNC'),
                        ],
                      ),
                    ],
                  ),
                  // Corps du tableau
                  if (_rows.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: const Text(
                        'Saisissez les données pour voir les résultats',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF8A94A6),
                          fontSize: 13,
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _rows.length,
                      itemBuilder: (context, index) {
                        final row = _rows[index];
                        final isLast = index == _rows.length - 1;
                        return Container(
                          decoration: BoxDecoration(
                            border: !isLast
                                ? const Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFE2E8F0),
                                    ),
                                  )
                                : null,
                          ),
                          child: Table(
                            columnWidths: const {
                              0: FlexColumnWidth(1),
                              1: FlexColumnWidth(2),
                              2: FlexColumnWidth(2),
                              3: FlexColumnWidth(2),
                            },
                            children: [
                              TableRow(
                                children: [
                                  _buildDataCell(row.year, isYear: true),
                                  _buildDataCell(_formatNumber(row.base)),
                                  _buildDataCell(
                                    _formatNumber(row.amortissement),
                                  ),
                                  _buildDataCell(
                                    _formatNumber(row.amortissement),
                                    isAmort: true,
                                  ),
                                  _buildDataCell(_formatNumber(row.vnc)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Taux d'amortissement
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0F8),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TAUX D'AMORTISSEMENT",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6272A4),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _taux != null ? '${_taux!.toStringAsFixed(2)}%' : '0.00%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: navyBlue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF8A94A6),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildDataCell(
    String text, {
    bool isYear = false,
    bool isAmort = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isYear ? FontWeight.w700 : FontWeight.w400,
          color: isYear
              ? navyBlue
              : isAmort
              ? const Color(0xFF2FD6A4)
              : const Color(0xFF2D3748),
        ),
      ),
    );
  }
}
