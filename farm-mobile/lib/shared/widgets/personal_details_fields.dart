import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';

typedef PersonalDetails = ({String fullName, String? dateOfBirth, String? sex});

class FullNameField extends StatelessWidget {
  const FullNameField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: value,
    enabled: enabled,
    maxLength: 120,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(
      labelText: context.tr('Full name'),
      prefixIcon: const Icon(Icons.person_outline),
    ),
    onChanged: onChanged,
  );
}

class OptionalPersonalDetailsFields extends StatelessWidget {
  const OptionalPersonalDetailsFields({
    super.key,
    required this.details,
    required this.onChanged,
    this.enabled = true,
  });

  final PersonalDetails details;
  final ValueChanged<PersonalDetails> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(details.dateOfBirth ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.cake_outlined),
          title: Text(context.tr('Date of birth (optional)')),
          subtitle: date == null
              ? null
              : Text(MaterialLocalizations.of(context).formatCompactDate(date)),
          onTap: !enabled
              ? null
              : () async {
                  final today = DateUtils.dateOnly(DateTime.now());
                  final earliest = DateTime(1900);
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: date != null && date.isBefore(earliest)
                        ? date
                        : earliest,
                    lastDate: today,
                    initialDate: date != null && !date.isAfter(today)
                        ? date
                        : today,
                    initialDatePickerMode: DatePickerMode.year,
                  );
                  if (picked != null && context.mounted) {
                    onChanged((
                      fullName: details.fullName,
                      dateOfBirth: picked.toIso8601String().split('T').first,
                      sex: details.sex,
                    ));
                  }
                },
          trailing: date == null
              ? const Icon(Icons.calendar_today_outlined)
              : IconButton(
                  tooltip: context.tr('Clear date of birth'),
                  onPressed: !enabled
                      ? null
                      : () => onChanged((
                          fullName: details.fullName,
                          dateOfBirth: null,
                          sex: details.sex,
                        )),
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
        const SizedBox(height: 8),
        Text(context.tr('Sex (optional)')),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final (value, label) in const [
              ('FEMALE', 'Female'),
              ('MALE', 'Male'),
              ('INTERSEX', 'Intersex'),
              (null, 'Not specified'),
            ])
              ChoiceChip(
                label: Text(context.tr(label)),
                selected: details.sex == value,
                onSelected: !enabled
                    ? null
                    : (_) => onChanged((
                        fullName: details.fullName,
                        dateOfBirth: details.dateOfBirth,
                        sex: value,
                      )),
              ),
          ],
        ),
      ],
    );
  }
}
