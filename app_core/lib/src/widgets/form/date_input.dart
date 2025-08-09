// Date input widget
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

class DateInput extends StatefulWidget {
  final GlobalKey<FormFieldState>? fieldKey;
  final String l10nKey;
  final String? l10nKeySummary;
  final IconData? iconData;
  final LocalDate? initialValue;
  final bool? autofocus;
  final FormFieldValidator<LocalDate>? validator;
  final FormFieldSetter<LocalDate>? onSaved;
  final void Function(LocalDate)? onFieldSubmitted;
  final AutovalidateMode? autovalidateMode;

  const DateInput({
    super.key,
    this.fieldKey,
    required this.l10nKey,
    this.l10nKeySummary,
    this.iconData,
    this.initialValue,
    this.autofocus,
    this.validator,
    this.onSaved,
    this.onFieldSubmitted,
    this.autovalidateMode,
  });

  @override
  State<DateInput> createState() => _DateInputState();
}

class _DateInputState extends State<DateInput> {
  late LocalDate _selectedDate;
  final TextEditingController _controller = TextEditingController();
  FormFieldState<LocalDate>? _formFieldState;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialValue ?? LocalDate.today();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateController();
  }

  void _updateController() {
    _controller.text = _selectedDate.formatDate(L10n.of(context).locale);
  }

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate.toDateTimeUtc(),
      firstDate: DateTime(2000),
      lastDate: LocalDate.today().toDateTimeUtc(),
      locale: L10n.of(context).locale,
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = LocalDate(pickedDate.year, pickedDate.month, pickedDate.day);
        _updateController();
      });
      
      // Update the FormField's value so onSaved gets the correct value
      _formFieldState?.didChange(_selectedDate);
      
      if (widget.onFieldSubmitted != null) {
        widget.onFieldSubmitted!(_selectedDate);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<LocalDate>(
      key: widget.fieldKey,
      initialValue: _selectedDate,
      autovalidateMode: widget.autovalidateMode,
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<LocalDate> state) {
        _formFieldState = state;
        final hasHelperText = widget.l10nKeySummary != null;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _controller,
              readOnly: true,
              autofocus: widget.autofocus ?? false,
              decoration: DefaultInputDecoration(
                labelText: L10n.of(context).t8(widget.l10nKey),
                iconData: widget.iconData,
                actionButton: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _selectDate,
                  tooltip: L10n.of(context).t8('Button.selectDate'),
                ),
              ).copyWith(
                errorText: state.errorText,
              ),
              onTap: _selectDate,
            ),
            if (hasHelperText) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  L10n.of(context).t8(widget.l10nKeySummary!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}