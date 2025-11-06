# Caption Genie Setup Guide

## 🚀 Quick Setup Instructions

Caption Genie requires a Hugging Face API token to generate captions. Follow these simple steps to get your app running:

### Step 1: Get Your Hugging Face API Token

1. **Sign up/Login** to Hugging Face:
   - Go to [huggingface.co](https://huggingface.co)
   - Create an account or sign in if you already have one
   - Verify your email address (required for token generation)

2. **Generate an Access Token**:
   - Click on your profile picture in the top-right corner
   - Select **"Settings"** from the dropdown menu
   - Navigate to the **"Access Tokens"** tab
   - Click **"New token"**
   - Give your token a name (e.g., "Caption Genie")
   - Select **"read"** role (sufficient for this app)
   - Click **"Generate a token"**
   - **Copy the token immediately** (you won't see it again!)

### Step 2: Configure the App

1. **Open the configuration file**:
   - Navigate to `lib/core/config/api_config.dart`
   - Find the line with `YOUR_HUGGING_FACE_TOKEN_HERE`

2. **Replace the placeholder**:
   ```dart
   // Replace this line:
   static const String _huggingFaceToken = 'YOUR_HUGGING_FACE_TOKEN_HERE';
   
   // With your actual token:
   static const String _huggingFaceToken = 'hf_your_actual_token_here';
   ```

### Step 3: Run the App

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the app**:
   ```bash
   flutter run -d chrome --web-port 8080
   ```

3. **Test caption generation**:
   - Upload an image
   - Select your preferred language and styles
   - Click "Generate Captions"
   - You should see AI-generated captions!

## 🔒 Security Notes

- **Keep your token secure**: Never share it publicly or commit it to version control
- **Token permissions**: The "read" role is sufficient for this app
- **Token management**: You can revoke and regenerate tokens anytime in your Hugging Face settings

## 🐛 Troubleshooting

### "Server error occurred" message:
- Check that you've replaced `YOUR_HUGGING_FACE_TOKEN_HERE` with your actual token
- Verify your token starts with `hf_`
- Ensure you have internet connectivity
- Try regenerating your token if it's not working

### "Invalid credentials" error:
- Your token may be expired or invalid
- Generate a new token from your Hugging Face settings
- Make sure you copied the complete token

### App not loading:
- Run `flutter clean && flutter pub get`
- Check that you're using Flutter web: `flutter run -d chrome`

## 🎉 You're All Set!

Once configured, Caption Genie will:
- Generate intelligent captions for your images
- Support multiple languages
- Offer various caption styles (casual, professional, creative, etc.)
- Provide voting and sharing features

Enjoy creating amazing captions! ✨