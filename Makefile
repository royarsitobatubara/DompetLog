b:
 	# flutter build apk --release --split-per-abi
	flutter build apk --release

c:
	flutter clean

d:
	flutter doctor

i:
    # adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
	# flutter install
	adb install -r build/app/outputs/flutter-apk/app-release.apk

p:
	flutter pub get

r: 
	flutter run

