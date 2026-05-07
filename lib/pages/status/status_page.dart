import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/pages/widgets/ticket_card_design.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class StatusPage extends StatefulWidget {
  final String status;
  const StatusPage({super.key, required this.status});

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  String token = '';
  GetProvider get getProvider => context.read<GetProvider>();

  Future<void> getData() async {
    token = await secureStorage.read(key: AppConstants.token) ?? "";
    setState(() {
      getProvider.isLoading = true;
    });

    await getProvider.fetchOnGoingComplaints(token);
    setState(() {
      getProvider.isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          '${widget.status} Complaints',
          style: Styles.textStyleMedium(context),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        iconTheme: IconThemeData(color: AppColor.blackColor),
        centerTitle: true,
      ),
      body: getProvider.isLoading
          ? Center(
              child: SizedBox(
                height: screenHeight * 0.25,
                width: screenWidth * 0.9,
                child: Lottie.asset(
                  ConstantLottieEffect.getLoading,
                  repeat: true,
                  animate: true,
                ),
              ),
            )
          : SafeArea(
              child: Consumer<GetProvider>(
                builder: (context, provider, _) {
                  final tickets = provider.complaintTickects
                      .where((ticket) => ticket.status == widget.status)
                      .toList();

                  if (tickets.isEmpty) {
                    return Column(
                      children: [
                        SizedBox(height: screenHeight * 0.15),
                        Center(
                          child: SizedBox(
                            height: screenHeight * 0.25,
                            width: screenWidth * 0.9,
                            child: Lottie.asset(
                              ConstantLottieEffect.empty,
                              repeat: true,
                              animate: true,
                            ),
                          ),
                        ),
                        Center(child: Text('No ${widget.status} complaints.')),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TicketCardDesign(ticket: ticket),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
