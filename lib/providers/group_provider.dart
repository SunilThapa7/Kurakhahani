import 'package:flutter/foundation.dart';
import '../models/group_model.dart';
import '../services/group_service.dart';

class GroupProvider with ChangeNotifier {
  final GroupService _groupService = GroupService();

  List<GroupModel> _groups = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<GroupModel> get groups => _groups;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  GroupProvider() {
    _initializeGroups();
  }

  void _initializeGroups() {
    _groupService.getUserGroups().listen(
      (groups) {
        _groups = groups;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<String?> createGroup({
    required String name,
    String description = '',
    required List<String> memberIds,
    String? imageUrl,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final groupId = await _groupService.createGroup(
        name: name,
        description: description,
        memberIds: memberIds,
        imageUrl: imageUrl,
      );

      return groupId;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<GroupModel?> getGroup(String groupId) async {
    try {
      return await _groupService.getGroup(groupId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<void> addMembers({
    required String groupId,
    required List<String> userIds,
  }) async {
    try {
      _setLoading(true);
      await _groupService.addMembersToGroup(groupId: groupId, userIds: userIds);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeMember({
    required String groupId,
    required String userId,
  }) async {
    try {
      _setLoading(true);
      await _groupService.removeMemberFromGroup(groupId: groupId, userId: userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> leaveGroup(String groupId) async {
    try {
      _setLoading(true);
      await _groupService.leaveGroup(groupId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
