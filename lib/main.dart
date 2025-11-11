import 'package:flutter/material.dart';

void main() {
  runApp(LoanEligibilityApp());
}

class LoanEligibilityApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan Eligibility Checker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: CustomerFormScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ---------------- SCREEN 1: INPUT FORM ----------------
class CustomerFormScreen extends StatefulWidget {
  @override
  _CustomerFormScreenState createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _salaryController = TextEditingController();
  final _debtController = TextEditingController();
  final _loanController = TextEditingController();

  void _checkEligibility() {
    if (_formKey.currentState!.validate()) {
      String name = _nameController.text.trim();
      int age = int.parse(_ageController.text);
      double salary = double.parse(_salaryController.text);
      double debts = double.parse(_debtController.text);
      double loanRequested = double.parse(_loanController.text);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            name: name,
            age: age,
            salary: salary,
            debts: debts,
            loanRequested: loanRequested,
          ),
        ),
      );
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _ageController.clear();
    _salaryController.clear();
    _debtController.clear();
    _loanController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Loan Eligibility Checker'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                "Enter Customer Details",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              _buildTextField("Name", _nameController, TextInputType.text),
              _buildTextField("Age", _ageController, TextInputType.number),
              _buildTextField("Monthly Salary (₹)", _salaryController, TextInputType.number),
              _buildTextField("Existing EMI / Debts (₹)", _debtController, TextInputType.number),
              _buildTextField("Loan Amount Requested (₹)", _loanController, TextInputType.number),
              SizedBox(height: 25),
              ElevatedButton(
                onPressed: _checkEligibility,
                style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 48)),
                child: Text("Check Eligibility"),
              ),
              SizedBox(height: 10),
              OutlinedButton(
                onPressed: _resetForm,
                style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 48)),
                child: Text("Reset"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, TextEditingController controller, TextInputType type) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Please enter $label";
          }
          if (type == TextInputType.number) {
            final num? number = num.tryParse(value);
            if (number == null || number < 0) {
              return "Enter a valid number";
            }
          }
          return null;
        },
      ),
    );
  }
}

// ---------------- SCREEN 2: RESULT SCREEN ----------------
class ResultScreen extends StatelessWidget {
  final String name;
  final int age;
  final double salary;
  final double debts;
  final double loanRequested;

  ResultScreen({
    required this.name,
    required this.age,
    required this.salary,
    required this.debts,
    required this.loanRequested,
  });

  @override
  Widget build(BuildContext context) {
    double dti = (debts / salary) * 100; // Debt-to-Income ratio
    double maxLoanAllowed = salary * 10; // 10× salary rule
    bool isEligible = true;
    String reason = "";

    if (age < 21 || age > 60) {
      isEligible = false;
      reason += "Age must be between 21 and 60.\n";
    }
    if (dti > 60) {
      isEligible = false;
      reason += "Debt-to-Income ratio exceeds 60%.\n";
    }
    if (loanRequested > maxLoanAllowed) {
      isEligible = false;
      reason += "Loan requested exceeds 10× monthly salary.\n";
    }

    // If eligible, calculate approved amount and EMI
    double approvedAmount = isEligible ? loanRequested : 0;
    double emi = isEligible ? (approvedAmount * 0.02) : 0; // Example EMI calc (2% of loan)

    return Scaffold(
      appBar: AppBar(
        title: Text('Eligibility Result'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Text(
                  "Customer Summary",
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                _buildDetailRow("Name", name),
                _buildDetailRow("Age", "$age"),
                _buildDetailRow("Monthly Salary", "₹${salary.toStringAsFixed(2)}"),
                _buildDetailRow("Existing Debts", "₹${debts.toStringAsFixed(2)}"),
                _buildDetailRow("Loan Requested", "₹${loanRequested.toStringAsFixed(2)}"),
                SizedBox(height: 20),
                Divider(),
                SizedBox(height: 10),
                Center(
                  child: isEligible
                      ? Column(
                          children: [
                            Text(
                              "✅ Eligible for Loan",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Approved Amount: ₹${approvedAmount.toStringAsFixed(2)}",
                              style: TextStyle(fontSize: 16),
                            ),
                            Text(
                              "Estimated EMI: ₹${emi.toStringAsFixed(2)} / month",
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Text(
                              "❌ Not Eligible",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Reason(s):\n$reason",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, color: Colors.red),
                            ),
                          ],
                        ),
                ),
                SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 48)),
                  child: Text("Recalculate"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          Text(value, style: TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
