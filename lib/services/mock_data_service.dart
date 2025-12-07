import '../models/user_model.dart';
import '../models/professional_model.dart';
import '../models/advice_request_model.dart';

/// Mock data service that provides realistic data for development
class MockDataService {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;
  MockDataService._internal();

  // Mock Users
  final List<UserModel> _mockUsers = [
    UserModel(
      id: 'user1',
      fullName: 'John Smith',
      email: 'john.smith@example.com',
      avatarUrl: null,
      bio: 'Homeowner looking for renovation advice',
      skills: [],
      isProfessional: false,
      hourlyRate: null,
      location: 'New York, NY',
      rating: null,
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
    ),
    UserModel(
      id: 'user2',
      fullName: 'Sarah Johnson',
      email: 'sarah.j@example.com',
      avatarUrl: null,
      bio: 'Experienced electrical contractor with 15+ years',
      skills: ['Electrical', 'Wiring', 'Safety'],
      isProfessional: true,
      hourlyRate: 75.0,
      location: 'Los Angeles, CA',
      rating: 4.9,
      createdAt: DateTime.now().subtract(const Duration(days: 200)),
    ),
    UserModel(
      id: 'user3',
      fullName: 'Mike Chen',
      email: 'mike.chen@example.com',
      avatarUrl: null,
      bio: 'Licensed plumber specializing in residential renovations',
      skills: ['Plumbing', 'Bathroom Renovation', 'Water Systems'],
      isProfessional: true,
      hourlyRate: 65.0,
      location: 'Chicago, IL',
      rating: 4.8,
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
    ),
    UserModel(
      id: 'user4',
      fullName: 'Emily Davis',
      email: 'emily.davis@example.com',
      avatarUrl: null,
      bio: 'HVAC specialist with expertise in energy-efficient systems',
      skills: ['HVAC', 'Heating', 'Cooling', 'Energy Efficiency'],
      isProfessional: true,
      hourlyRate: 80.0,
      location: 'Houston, TX',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    UserModel(
      id: 'user5',
      fullName: 'David Wilson',
      email: 'david.w@example.com',
      avatarUrl: null,
      bio: 'Architect with 20 years of residential design experience',
      skills: ['Architecture', 'Design', 'Planning', 'Permits'],
      isProfessional: true,
      hourlyRate: 120.0,
      location: 'San Francisco, CA',
      rating: 4.7,
      createdAt: DateTime.now().subtract(const Duration(days: 300)),
    ),
    UserModel(
      id: 'user6',
      fullName: 'Lisa Anderson',
      email: 'lisa.a@example.com',
      avatarUrl: null,
      bio: 'General contractor specializing in kitchen renovations',
      skills: ['General Contracting', 'Kitchen Renovation', 'Cabinetry'],
      isProfessional: true,
      hourlyRate: 70.0,
      location: 'Miami, FL',
      rating: 4.6,
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
    ),
    UserModel(
      id: 'user7',
      fullName: 'Robert Brown',
      email: 'robert.b@example.com',
      avatarUrl: null,
      bio: 'Looking to renovate my 1950s home',
      skills: [],
      isProfessional: false,
      hourlyRate: null,
      location: 'Boston, MA',
      rating: null,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    UserModel(
      id: 'user8',
      fullName: 'Jennifer Martinez',
      email: 'jennifer.m@example.com',
      avatarUrl: null,
      bio: 'Interior designer and renovation consultant',
      skills: ['Interior Design', 'Color Consultation', 'Space Planning'],
      isProfessional: true,
      hourlyRate: 90.0,
      location: 'Seattle, WA',
      rating: 4.9,
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    ),
  ];

  // Mock Professionals
  final List<ProfessionalModel> _mockProfessionals = [
    ProfessionalModel(
      id: 'prof1',
      userId: 'user2',
      categories: ['Electrical'],
      description: 'Experienced electrical contractor with 15+ years of experience. Specialized in residential renovations, safety upgrades, and smart home installations.',
      hourlyRate: 75.0,
      availabilityJson: {'monday': true, 'tuesday': true, 'wednesday': true, 'thursday': true, 'friday': true},
      createdAt: DateTime.now().subtract(const Duration(days: 200)),
    ),
    ProfessionalModel(
      id: 'prof2',
      userId: 'user3',
      categories: ['Plumbing'],
      description: 'Licensed plumber with expertise in bathroom renovations, kitchen plumbing, and water system upgrades. Available for consultations and full installations.',
      hourlyRate: 65.0,
      availabilityJson: {'monday': true, 'tuesday': true, 'wednesday': true, 'thursday': true, 'friday': true, 'saturday': true},
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
    ),
    ProfessionalModel(
      id: 'prof3',
      userId: 'user4',
      categories: ['HVAC'],
      description: 'HVAC specialist focusing on energy-efficient heating and cooling systems. Expert in modern heat pumps, ductless systems, and smart thermostats.',
      hourlyRate: 80.0,
      availabilityJson: {'monday': true, 'tuesday': true, 'wednesday': true, 'thursday': true, 'friday': true},
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    ProfessionalModel(
      id: 'prof4',
      userId: 'user5',
      categories: ['Architecture'],
      description: 'Registered architect with 20 years of residential design experience. Specializes in renovation planning, permit applications, and design consultations.',
      hourlyRate: 120.0,
      availabilityJson: {'monday': true, 'tuesday': true, 'wednesday': true, 'thursday': true, 'friday': true},
      createdAt: DateTime.now().subtract(const Duration(days: 300)),
    ),
    ProfessionalModel(
      id: 'prof5',
      userId: 'user6',
      categories: ['General Contracting'],
      description: 'General contractor specializing in kitchen and bathroom renovations. Full-service from design to completion with attention to detail.',
      hourlyRate: 70.0,
      availabilityJson: {'monday': true, 'tuesday': true, 'wednesday': true, 'thursday': true, 'friday': true, 'saturday': true},
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
    ),
    ProfessionalModel(
      id: 'prof6',
      userId: 'user8',
      categories: ['Interior Design'],
      description: 'Interior designer and renovation consultant. Expert in color schemes, space planning, and material selection for residential renovations.',
      hourlyRate: 90.0,
      availabilityJson: {'monday': true, 'tuesday': true, 'wednesday': true, 'thursday': true, 'friday': true},
      createdAt: DateTime.now().subtract(const Duration(days: 120)),
    ),
  ];

  // Mock Advice Requests
  final List<AdviceRequestModel> _mockRequests = [
    AdviceRequestModel(
      id: 'req1',
      userId: 'user1',
      title: 'Kitchen Electrical Upgrade Needed',
      description: 'I need to upgrade my kitchen electrical system to support new appliances. The current wiring is outdated and I\'m planning to install a double oven and induction cooktop. Looking for advice on panel upgrades and circuit requirements.',
      category: 'Electrical',
      address: '123 Main St, New York, NY 10001',
      status: RequestStatus.open,
      photos: [],
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    AdviceRequestModel(
      id: 'req2',
      userId: 'user7',
      title: 'Bathroom Renovation Planning',
      description: 'Planning a complete bathroom renovation in my 1950s home. Need advice on plumbing layout, fixture selection, and whether to move the toilet location. Looking for professional guidance before starting.',
      category: 'Plumbing',
      address: '456 Oak Ave, Boston, MA 02101',
      status: RequestStatus.open,
      photos: [],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    AdviceRequestModel(
      id: 'req3',
      userId: 'user1',
      title: 'HVAC System Replacement Consultation',
      description: 'My 20-year-old HVAC system needs replacement. I want to explore energy-efficient options including heat pumps and ductless mini-splits. Need advice on sizing, installation requirements, and cost estimates.',
      category: 'HVAC',
      address: '123 Main St, New York, NY 10001',
      status: RequestStatus.open,
      photos: [],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AdviceRequestModel(
      id: 'req4',
      userId: 'user7',
      title: 'Home Addition Design and Permits',
      description: 'Planning to add a 400 sq ft master bedroom suite. Need architectural services for design, structural planning, and permit applications. Looking for someone experienced with local building codes.',
      category: 'Architecture',
      address: '456 Oak Ave, Boston, MA 02101',
      status: RequestStatus.open,
      photos: [],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    AdviceRequestModel(
      id: 'req5',
      userId: 'user1',
      title: 'Kitchen Layout and Design Consultation',
      description: 'Want to redesign my kitchen layout for better workflow. Need advice on cabinet placement, appliance positioning, and overall design. Looking for both functional and aesthetic guidance.',
      category: 'Interior Design',
      address: '123 Main St, New York, NY 10001',
      status: RequestStatus.open,
      photos: [],
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    AdviceRequestModel(
      id: 'req6',
      userId: 'user7',
      title: 'Whole House Renovation Planning',
      description: 'Planning a comprehensive renovation of my 1950s home. Need a general contractor to help coordinate multiple trades including electrical, plumbing, HVAC, and structural work. Looking for project management expertise.',
      category: 'General Contracting',
      address: '456 Oak Ave, Boston, MA 02101',
      status: RequestStatus.open,
      photos: [],
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];

  // Getters
  List<UserModel> get mockUsers => List.unmodifiable(_mockUsers);
  List<ProfessionalModel> get mockProfessionals => List.unmodifiable(_mockProfessionals);
  List<AdviceRequestModel> get mockRequests => List.unmodifiable(_mockRequests);

  // Helper methods
  UserModel? getUserById(String id) {
    try {
      return _mockUsers.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  ProfessionalModel? getProfessionalById(String id) {
    try {
      return _mockProfessionals.firstWhere((prof) => prof.id == id);
    } catch (e) {
      return null;
    }
  }

  ProfessionalModel? getProfessionalByUserId(String userId) {
    try {
      return _mockProfessionals.firstWhere((prof) => prof.userId == userId);
    } catch (e) {
      return null;
    }
  }

  AdviceRequestModel? getRequestById(String id) {
    try {
      return _mockRequests.firstWhere((req) => req.id == id);
    } catch (e) {
      return null;
    }
  }

  List<ProfessionalModel> getProfessionalsByCategory(String? category) {
    if (category == null) return _mockProfessionals;
    return _mockProfessionals.where((prof) => prof.categories.contains(category)).toList();
  }

  List<AdviceRequestModel> getRequestsByCategory(String? category) {
    if (category == null) return _mockRequests;
    return _mockRequests.where((req) => req.category == category).toList();
  }

  List<AdviceRequestModel> getRequestsByUserId(String userId) {
    return _mockRequests.where((req) => req.userId == userId).toList();
  }

  // Simulate async operations with small delay for realism
  Future<List<UserModel>> getUsers() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _mockUsers;
  }

  Future<List<ProfessionalModel>> getProfessionals({
    String? category,
    double? maxHourlyRate,
    double? minRating,
    String? location,
    int limit = 50,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    var filtered = _mockProfessionals;
    
    if (category != null) {
      filtered = filtered.where((p) => p.categories.contains(category)).toList();
    }
    
    if (maxHourlyRate != null) {
      filtered = filtered.where((p) => p.hourlyRate <= maxHourlyRate).toList();
    }
    
    if (minRating != null) {
      filtered = filtered.where((p) {
        final user = getUserById(p.userId);
        return user?.rating != null && user!.rating! >= minRating;
      }).toList();
    }
    
    if (location != null) {
      filtered = filtered.where((p) {
        final user = getUserById(p.userId);
        return user?.location?.toLowerCase().contains(location.toLowerCase()) ?? false;
      }).toList();
    }
    
    return filtered.take(limit).toList();
  }

  Future<List<AdviceRequestModel>> getOpenRequests({String? category}) async {
    await Future.delayed(const Duration(milliseconds: 150));
    var filtered = _mockRequests.where((r) => r.status == RequestStatus.open).toList();
    
    if (category != null) {
      filtered = filtered.where((r) => r.category == category).toList();
    }
    
    return filtered;
  }

  Future<AdviceRequestModel?> getRequestByIdAsync(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return getRequestById(id);
  }

  Future<ProfessionalModel?> getProfessionalByIdAsync(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return getProfessionalById(id);
  }

  Future<ProfessionalModel?> getProfessionalByUserIdAsync(String userId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return getProfessionalByUserId(userId);
  }

  Future<UserModel?> getUserByIdAsync(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return getUserById(id);
  }
}

