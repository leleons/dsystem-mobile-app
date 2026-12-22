import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/parsers.dart';
import '../../core/status_labels.dart';
import '../../core/ui_feedback.dart';
import '../../data/models/customer.dart';
import '../../data/services/erp_controller.dart';
import '../../data/validators/customer_validators.dart';

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.customerId});

  final String? customerId;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _tradeName = TextEditingController();
  final _document = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _segment = TextEditingController();
  final _creditLimit = TextEditingController();
  CustomerStatus _status = CustomerStatus.active;
  bool _saving = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  bool get _isEditing => widget.customerId != null;

  @override
  void initState() {
    super.initState();
    if (widget.customerId != null) {
      final customer = context.read<ErpController>().customerById(
        widget.customerId!,
      );
      if (customer != null) {
        _name.text = customer.name;
        _tradeName.text = customer.tradeName;
        _document.text = customer.document;
        _email.text = customer.email;
        _phone.text = customer.phone;
        _city.text = customer.city;
        _state.text = customer.state;
        _segment.text = customer.segment;
        _creditLimit.text = customer.creditLimit.toStringAsFixed(2).replaceAll('.', ',');
        _status = customer.status;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _tradeName.dispose();
    _document.dispose();
    _email.dispose();
    _phone.dispose();
    _city.dispose();
    _state.dispose();
    _segment.dispose();
    _creditLimit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final erp = context.read<ErpController>();
      final limit = Parsers.decimal(_creditLimit.text) ?? 0;
      if (_isEditing) {
        await erp.customers.update(
          widget.customerId!,
          name: _name.text,
          tradeName: _tradeName.text,
          document: _document.text,
          email: _email.text,
          phone: _phone.text,
          city: _city.text,
          state: _state.text,
          segment: _segment.text,
          status: _status,
          creditLimit: limit,
        );
      } else {
        await erp.customers.create(
          name: _name.text,
          tradeName: _tradeName.text,
          document: _document.text,
          email: _email.text,
          phone: _phone.text,
          city: _city.text,
          state: _state.text,
          segment: _segment.text,
          status: _status,
          creditLimit: limit,
        );
      }
      if (!mounted) return;
      showErpMessage(
        context,
        _isEditing ? 'Cliente atualizado.' : 'Cliente cadastrado.',
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showErpError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar cliente' : 'Novo cliente'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: CustomerValidators.name,
              decoration: const InputDecoration(
                labelText: 'Razão social',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tradeName,
              textInputAction: TextInputAction.next,
              validator: CustomerValidators.tradeName,
              decoration: const InputDecoration(
                labelText: 'Nome fantasia',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _document,
              textInputAction: TextInputAction.next,
              validator: CustomerValidators.document,
              decoration: const InputDecoration(
                labelText: 'CPF ou CNPJ',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: CustomerValidators.email,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: CustomerValidators.phone,
              decoration: const InputDecoration(
                labelText: 'Telefone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _city,
                    textInputAction: TextInputAction.next,
                    validator: CustomerValidators.city,
                    decoration: const InputDecoration(labelText: 'Cidade'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _state,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    validator: CustomerValidators.state,
                    decoration: const InputDecoration(labelText: 'UF'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _segment,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Segmento',
                prefixIcon: Icon(Icons.category_outlined),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<CustomerStatus>(
              // ignore: deprecated_member_use
              value: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                for (final status in CustomerStatus.values)
                  DropdownMenuItem(
                    value: status,
                    child: Text(StatusLabels.customer(status)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _creditLimit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: CustomerValidators.creditLimit,
              decoration: const InputDecoration(
                labelText: 'Limite de crédito',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEditing ? 'Salvar alterações' : 'Cadastrar'),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}
