import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:presen_app/core/components/custom_app_bar.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/utils/log_message.dart';
import 'package:presen_app/features/history/domain/entities/history.dart';
import 'package:presen_app/features/history/presentation/providers/history_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:table_calendar/table_calendar.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _timeFormat = DateFormat('HH:mm:ss');

  final _colorFull = AppColor.actionTeal;

  final _colorPartial = const Color(0xFFF59E0B);

  DateTime _focusedDay = DateTime.now();

  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  HistoryType? _getAttendanceStatus(
    List<HistoryCalendar> histories,
    DateTime date,
  ) {
    return histories
        .firstWhereOrNull(
          (h) => _normalizeDate(h.dateTime) == _normalizeDate(date),
        )
        ?.type;
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyStreamProvider);

    final history = historyAsync.when(
      data: (h) => h,
      error: (_, _) => null,
      loading: () => null,
    );

    final isCheckInDone = history?.isCheckInDone ?? false;

    final isCheckOutDone = history?.isCheckOutDone ?? false;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColor.gradientTop, AppColor.gradientBottom],
          stops: const [0.0, 0.4],
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            children: [
              SizedBox(height: 5.h),

              const CustomAppBar(),

              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.w),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primarySlate.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _buildCalendar(),
              ),

              SizedBox(height: 4.h),

              Text(
                DateFormat(
                  'd MMMM yyyy',
                ).format(_selectedDay ?? DateTime.now()),
                style: TextStyle(
                  fontSize: AppFontSize.large.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primarySlate,
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 1.h, bottom: 3.h),
                height: 4,
                width: 10.w,
                decoration: BoxDecoration(
                  color: AppColor.actionTeal,
                  borderRadius: BorderRadius.circular(0.5.w),
                ),
              ),

              _buildDetailCard(
                type: 'CHECK IN',
                time: isCheckInDone
                    ? '${_timeFormat.format(history!.checkInTime!)} WIB'
                    : '',
                latitude: history?.checkInLatitude,
                longitude: history?.checkInLongitude,
                location: isCheckInDone ? history!.checkInLocation! : '',
                isCheckIn: true,
                isRecorded: isCheckInDone,
              ),

              SizedBox(height: 2.h),

              _buildDetailCard(
                type: 'CHECK OUT',
                time: isCheckOutDone
                    ? '${_timeFormat.format(history!.checkOutTime!)} WIB'
                    : '',
                latitude: history?.checkOutLatitude,
                longitude: history?.checkOutLongitude,
                location: isCheckOutDone ? history!.checkOutLocation! : '',
                isCheckIn: false,
                isRecorded: isCheckOutDone,
              ),

              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2020, 1, 1),
          lastDay: DateTime.now(),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
            ref.read(currentDateTimeProvider.notifier).state = selectedDay;
          },
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: AppFontSize.large.sp,
              fontWeight: FontWeight.w700,
              color: AppColor.primarySlate,
            ),
            leftChevronIcon: Icon(
              Icons.arrow_back_rounded,
              color: AppColor.primarySlate,
              size: 5.w,
            ),
            rightChevronIcon: Icon(
              Icons.arrow_forward_rounded,
              color: AppColor.primarySlate,
              size: 5.w,
            ),
          ),
          calendarStyle: CalendarStyle(
            outsideDaysVisible: false,
            disabledTextStyle: TextStyle(color: Colors.grey[300]),
          ),
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, focusedDay) {
              final historiesAsync = ref.watch(historyCalendarStreamProvider);

              return historiesAsync.when(
                data: (histories) {
                  final type = _getAttendanceStatus(histories, day);

                  if (type == null) return null;

                  final markerColor = switch (type) {
                    HistoryType.full => _colorFull,
                    HistoryType.partial => _colorPartial,
                  };

                  return Container(
                    margin: EdgeInsets.all(1.5.w),
                    decoration: BoxDecoration(
                      color: markerColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppFontSize.medium.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
                error: (e, st) {
                  LogMessage.log.e(e.toString(), error: e, stackTrace: st);
                  return null;
                },
                loading: () => null,
              );
            },
            selectedBuilder: (context, day, focusedDay) {
              return Container(
                margin: EdgeInsets.all(1.w),
                decoration: BoxDecoration(
                  color: AppColor.primarySlate,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppFontSize.medium.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),

        SizedBox(height: 3.h),

        Divider(color: AppColor.borderColor),

        SizedBox(height: 2.h),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildLegendItem(_colorFull, 'Hadir Penuh'),
            _buildLegendItem(_colorPartial, 'Tidak Lengkap'),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 3.w,
          height: 3.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 0.75.w),
        Text(
          label,
          style: TextStyle(
            fontSize: AppFontSize.small.sp,
            color: AppColor.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required String type,
    required String time,
    double? latitude,
    double? longitude,
    required String location,
    required bool isCheckIn,
    required bool isRecorded,
  }) {
    final color = isCheckIn ? AppColor.actionTeal : Colors.red;
    final bgColor = isCheckIn
        ? AppColor.actionTeal.withOpacity(0.1)
        : Colors.red.withOpacity(0.1);

    return GestureDetector(
      onTap: () {
        if (latitude == null || longitude == null) return;
      },
      child: Container(
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4.w),
          border: Border.all(color: AppColor.borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColor.primarySlate.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: isRecorded ? bgColor : Colors.grey[100],
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: Icon(
                isCheckIn
                    ? Icons.arrow_outward_rounded
                    : Icons.call_received_rounded,
                color: isRecorded ? color : Colors.grey[400],
                size: 6.w,
              ),
            ),
            SizedBox(width: 4.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type,
                    style: TextStyle(
                      fontSize: AppFontSize.medium.sp,
                      fontWeight: FontWeight.w800,
                      color: isRecorded ? color : Colors.grey[500],
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    isRecorded ? time : '-- : -- : -- WIB',
                    style: TextStyle(
                      fontSize: AppFontSize.medium.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primarySlate,
                    ),
                  ),
                  SizedBox(height: 1.5.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 5.w,
                        color: AppColor.textSecondary,
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lokasi Kehadiran',
                              style: TextStyle(
                                fontSize: AppFontSize.small.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textSecondary,
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              isRecorded
                                  ? location
                                  : 'Data lokasi tidak tersedia',
                              style: TextStyle(
                                fontSize: AppFontSize.small.sp,
                                color: AppColor.primarySlate,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
