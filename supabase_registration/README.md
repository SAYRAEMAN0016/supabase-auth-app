# Supabase Registration & Login (Flutter)

1. Edit lib/config.dart: paste your Project URL and Publishable key.
2. In this folder run:
     flutter create . --org com.student --project-name supabase_registration --platforms=web,android
     flutter pub get
     flutter run -d chrome --web-port 3000
3. Supabase Dashboard > Authentication:
     Sign In / Providers > Email: enabled, "Confirm email" ON
     URL Configuration: Site URL = http://localhost:3000
