# Build Instructions

## Initial Setup

1. **Install Flutter Dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate Code Files**
   
   The models use code generation (json_serializable, freezed). Run:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
   
   This will generate the `.g.dart` files for all models.

3. **Configure Supabase**
   
   Edit `lib/utils/config.dart` and add your Supabase credentials:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

4. **Set up Database**
   
   Run the SQL script in `database/schema.sql` in your Supabase SQL Editor.

5. **Create Storage Buckets**
   
   In Supabase Dashboard > Storage, create:
   - `avatars` (public)
   - `request-photos` (public)

## Running the App

### Web
```bash
flutter run -d chrome
```

### Development Mode
```bash
flutter run -d chrome --debug
```

## Regenerating Code

After modifying models, regenerate code:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Or watch for changes:
```bash
flutter pub run build_runner watch
```

## Troubleshooting

### Import Errors
- Run `flutter pub get` again
- Make sure code generation has been run
- Check that all `.g.dart` files exist in the models directory

### Database Errors
- Verify Supabase credentials are correct
- Check that schema.sql has been executed
- Ensure RLS policies are set up correctly

### Build Errors
- Clean and rebuild: `flutter clean && flutter pub get`
- Delete `.dart_tool` folder and regenerate

