import 'package:customerapp/utils/app_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ExtraAssistanceBottomSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _ExtraAssistanceSheet(),
    );
  }
}

class _ExtraAssistanceSheet extends StatelessWidget {
  const _ExtraAssistanceSheet();

  @override
  Widget build(BuildContext context) {
    final notes = [
      'airport_transfer_extra_notes_1'.tr(),
      'airport_transfer_extra_notes_2'.tr(),
      'airport_transfer_extra_notes_3'.tr(),
      'airport_transfer_extra_notes_4'.tr(),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 85,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFF3F3F3F),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              itemCount: notes.length,
              separatorBuilder: (_, __) => const Divider(
                color: Color(0xFFE4F6FA),
                height: 1,
                indent: 40,
              ),
              itemBuilder: (context, index) => _NoteItem(text: notes[index]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: AppButton(
              text: 'got_it'.tr(),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteItem extends StatelessWidget {
  final String text;
  const _NoteItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 2),
            child: const Icon(
              Icons.info_outline,
              color: Color(0xFF11A0B3),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
