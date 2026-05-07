import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:government_handling/pages/widgets/ticket_card_design.dart';
import 'package:government_handling/provider/get_provider.dart';
import 'package:government_handling/util/app_constant.dart';
import 'package:government_handling/util/constant_image.dart';
import 'package:lottie/lottie.dart';

import 'package:provider/provider.dart';

class ResolvedPage extends StatefulWidget {
  final String page;
  const ResolvedPage({super.key, required this.page});

  @override
  State<ResolvedPage> createState() => _ResolvedPageState();
}

class _ResolvedPageState extends State<ResolvedPage> {
  String token = '';
   final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  GetProvider get getProvider => context.read<GetProvider>();

  Future<void> getData() async {
   token = await secureStorage.read(key: AppConstants.token) ?? "";
   
    setState(() {
      getProvider.isLoading = true;
    });

    await getProvider.fetchReSolvedComplaints(token);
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
          : SingleChildScrollView(
              child: SafeArea(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        SizedBox(
                          height: widget.page == "home"
                              ? screenHeight * 0.05
                              : 0,
                        ),

                        Consumer<GetProvider>(
                          builder: (context, provider, _) {
                            final tickets = provider.complaintTickects;

                            if (tickets.isEmpty) {
                              return Column(
                                children: [
                                  SizedBox(height: screenHeight * 0.25),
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
                                  SizedBox(height: 20),
                                  const Center(
                                    child: Text('No ReSolved Complaints.',textScaler: TextScaler.linear(1),),
                                    
                                  ),
                                ],
                              );
                            }

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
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
                      ],
                    ),
                    if (widget.page == "home")
                      Positioned(
                        top: 10,
                        left: 10,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
