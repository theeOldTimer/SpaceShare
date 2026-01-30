library user_repository;

/// --- 1. Export Data Models ---
/// This exports MyUser, Property, Booking, and any other models
/// defined in your models barrel file.
export 'src/models/models.dart';

/// --- 2. Export Abstract Interfaces (Contracts) ---
/// These define the "blueprints" your app depends on, allowing
/// you to swap implementations (e.g., Mock for testing) easily.
export 'src/user_repo.dart';
// export 'src/property_repo.dart'; // Export these if you have abstract versions
// export 'src/booking_repo.dart';

/// --- 3. Export Concrete Supabase Implementations ---
/// These are the classes that contain the actual Supabase SDK logic.
export 'src/supabase_user_repo.dart';
export 'src/supabase_property_repo.dart';
export 'src/supabase_booking_repo.dart';

/// --- 4. Export Exceptions (Optional but recommended) ---
/// If you create custom auth exceptions, export them here as well.
// export 'src/exceptions/auth_exceptions.dart';
