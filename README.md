# Flutter Order Analyzer

A Flutter mobile application that fetches products from the DummyJSON API, analyzes order text using AI language models, matches items to products, and displays results in a comprehensive table with calculations.

## Features

- **Product Management**: Fetches and displays products from DummyJSON API (title and price)
- **Product Search**: Real-time search functionality to filter products by name or category
- **AI-Powered Order Analysis**: Pastes order text and uses AI to extract product names and quantities
- **Smart Product Matching**: Automatically matches AI-extracted items to available products
- **Order Calculation**: Calculates individual item totals and grand total
- **JSON Export**: Export order analysis results to a downloadable JSON file
- **Clean Architecture**: Implements Clean Architecture with BLoC pattern for maintainability
- **Error Handling**: Comprehensive error handling for network, API, and AI failures

## Architecture

The application follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                    # Shared utilities and configurations
│   ├── config/             # App configuration management
│   ├── error/              # Error handling classes
│   └── utils/              # Utility classes
├── features/
│   ├── products/           # Product management feature
│   │   ├── domain/         # Business logic layer
│   │   ├── data/           # Data access layer
│   │   └── presentation/   # UI layer with BLoC
│   └── orders/             # Order analysis feature
│       ├── domain/         # Business logic layer
│       ├── data/           # Data access layer (AI service)
│       └── presentation/   # UI layer with BLoC
└── injection_container.dart # Dependency injection setup
```

## Screens

### 1. Products Screen
- Displays list of products fetched from `https://dummyjson.com/products?limit=50`
- Shows product title, category, and price
- Includes product images with error handling
- **Search bar**: Real-time filtering of products by name or category
- Navigation to Order Analysis screen

### 2. Order Analysis Screen
- Text input field for pasting order text
- AI analysis button to process the order
- Results table showing:
  - Product Name (matched or original)
  - Quantity
  - Unit Price (if matched)
  - Total Price (if matched)
  - Match status (clear indication for unmatched items)
- Summary with total items, matched/unmatched counts, and grand total
- **Export to JSON**: Download analysis results as a formatted JSON file

## Configuration

### AI API Key Setup

The application uses Google Gemini for order text analysis. The config is loaded as a Flutter asset (works on mobile and web — see web security note).

1. Copy the example configuration file:
   ```bash
   cp config/app_config.example.json config/app_config.json
   ```

2. Edit `config/app_config.json` with your Gemini API key:
   ```json
   {
     "ai_api_key": "YOUR_GEMINI_API_KEY",
     "ai_base_url": "https://generativelanguage.googleapis.com",
     "ai_model": "gemini-1.5-pro-latest",
     "ai_api_version": "v1",
     "api_base_url": "https://dummyjson.com"
   }
   ```

3. Important (Web/CORS): When running on the web, anything in this file is shipped to the browser. Do not put sensitive keys in a production web build. For production web builds, use a thin server proxy that injects the API key server-side.

### Configuration File Format

- **File Path**: `config/app_config.json`
- **Required fields**:
  - `ai_api_key`: Your Google Gemini API key
  - `api_base_url`: Base URL for product API (defaults to DummyJSON)
  - `ai_model`: Gemini model (e.g., gemini-1.5-pro-latest)
  - `ai_base_url`: Google Generative Language API base (default: https://generativelanguage.googleapis.com)
  - `ai_api_version`: API version (default: v1)
  
### Error Handling for Missing Configuration

If the `config/app_config.json` file is missing, the app will fall back to `config/app_config.example.json`. If the API key is missing or invalid, the Order Analysis feature will be disabled and a clear message shown.

## Installation & Setup

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code
- OpenAI API account and key

### Setup Steps

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd flutter-order-analyzer
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure AI API key** (see Configuration section above)

4. **Run the application**:
   ```bash
   flutter run
   ```

## Dependencies

- **flutter_bloc**: State management with BLoC pattern
- **equatable**: Value equality for Dart classes
- **http**: HTTP client for API requests
- **json_annotation**: JSON serialization support
- **get_it**: Dependency injection container

## Testing Data

Use these example order texts to test the AI analysis feature:

### Example 1:
```
I need 2 bottles of Calvin Klein CK One, 1 Chanel Coco Noir, and 3 Red Lipsticks please.
```

### Example 2:
```
Order: 1x Essence Mascara Lash Princess, 2x Powder Canister, and 1x Red Nail Polish.
```

### Example 3:
```
Please send me 1 Dior J'adore perfume, 2 Eyeshadow Palettes with Mirror, and 1 Gucci Bloom.
```

## Features in Detail

### Product Matching Algorithm

The application uses a sophisticated matching algorithm:

1. **Exact Match**: Direct string comparison (case-insensitive)
2. **Partial Match**: Substring matching in both directions
3. **Word Matching**: Individual word comparison for complex product names
4. **Fallback**: Items that don't match are marked as "NIEDOPASOWANE" (Unmatched)

### Error Handling

- **Network Errors**: Retry mechanisms and user-friendly messages
- **API Failures**: Graceful degradation with error display
- **AI Service Errors**: Clear indication when AI analysis fails
- **Configuration Issues**: Startup validation with helpful error messages

### State Management

- **BLoC Pattern**: Reactive state management for both features
- **Event-Driven**: User actions trigger events that update state
- **Stream-Based**: Real-time UI updates based on state changes

## Development

### Adding New AI Providers

To add support for other AI providers:

1. Implement the `AIService` interface in `features/orders/domain/repositories/`
2. Create the service implementation in `features/orders/data/services/`
3. Update the dependency injection in `injection_container.dart`
4. Modify the configuration schema as needed

### Extending Product Sources

To add more product sources:

1. Extend the `ProductRepository` interface
2. Implement new data sources in `features/products/data/datasources/`
3. Update the repository implementation to handle multiple sources

## License

This project is created as a technical demonstration and learning resource.

## Support

For issues related to:
- **Configuration**: Check the config file format and API key validity
- **AI Analysis**: Ensure your OpenAI API key has sufficient credits
- **Network Issues**: Verify internet connection and API endpoints
- **Build Issues**: Run `flutter clean` and `flutter pub get`