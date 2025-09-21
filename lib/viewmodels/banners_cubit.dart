import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/banner.dart';
import '../services/admin_service.dart';
import 'dart:io';

part 'banners_state.dart';

class BannersCubit extends Cubit<BannersState> {
  BannersCubit() : super(BannersInitial());

  Future<void> loadBanners() async {
    emit(BannersLoading());
    try {
      final data = await AdminService.getAdminBanners();
      final banners = (data)
        .map((e) => BannerModel.fromJson(e))
        .toList();
      emit(BannersLoaded(banners));
    } catch (e) {
      emit(BannersError(e.toString()));
    }
  }

  Future<void> addBanner(BannerModel banner) async {
    emit(BannersLoading());
    try {
      await AdminService.createBanner(banner.toJson());
      await loadBanners();
    } catch (e) {
      emit(BannersError(e.toString()));
    }
  }

  Future<void> editBanner(BannerModel banner) async {
    emit(BannersLoading());
    try {
      await AdminService.updateBanner(banner.id, banner.toJson());
      await loadBanners();
    } catch (e) {
      emit(BannersError(e.toString()));
    }
  }

  Future<void> deleteBanner(int id) async {
    emit(BannersLoading());
    try {
      await AdminService.deleteBanner(id);
      await loadBanners();
    } catch (e) {
      emit(BannersError(e.toString()));
    }
  }

  Future<String?> uploadBannerImage(File imageFile) async {
    emit(BannersLoading());
    try {
      final url = await AdminService.uploadBannerImage(imageFile);
      return url;
    } catch (e) {
      emit(BannersError(e.toString()));
      return null;
    }
  }
} 