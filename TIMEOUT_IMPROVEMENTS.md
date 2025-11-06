# Caption Generation Timeout Improvements

## Summary
Increased timeouts across the caption generation pipeline to ensure all selected captions can be fully generated, especially when multiple styles are selected.

## Changes Made

### 1. AIService Timeouts (`lib/data/services/ai_service.dart`)

#### Overall Generation Timeout
- **Before**: 2 minutes total
- **After**: 4 minutes total
- **Reason**: When generating multiple captions (e.g., 3-4 styles), each needs sufficient time for AI generation

#### Per-Style Caption Timeout
- **Before**: 25 seconds per caption
- **After**: 45 seconds per caption
- **Reason**: Allows the AI more time to generate unique, high-quality captions, especially for romantic and emotional styles

#### Image Analysis Timeout
- **Before**: 15 seconds
- **After**: 30 seconds
- **Reason**: Better image analysis leads to more accurate and relevant captions

### 2. API Fallback Service Timeouts (`lib/data/services/api_fallback_service.dart`)

#### Facebook Captions API Request
- **Before**: 30 seconds
- **After**: 60 seconds
- **Reason**: Multiple captions are generated in one request, needs more time

#### Image Description API Request
- **Before**: 30 seconds
- **After**: 45 seconds
- **Reason**: Better image analysis takes more time but produces better results

#### Styled Caption Generation API Request
- **Before**: 30 seconds
- **After**: 45 seconds
- **Reason**: Style-specific caption generation requires more processing time

#### Translation API Request
- **Before**: 30 seconds
- **After**: 45 seconds
- **Reason**: Accurate translation, especially to Bangla, needs sufficient time

### 3. Romantic Caption Fallbacks (`lib/data/services/ai_service.dart`)

#### English Captions
- **Before**: 3 fallback captions
- **After**: 6 fallback captions
- **Reason**: More variety reduces repetition when API times out or fails

#### Bangla Captions
- **Before**: 3 fallback captions
- **After**: 8 fallback captions
- **Reason**: Significantly more variety for Bangla romantic captions to prevent repetition

## Expected Behavior

### Normal Operation (API succeeds)
- Image analysis: up to 30 seconds
- Each caption generation: up to 45 seconds (parallel)
- Multiple captions (e.g., 3 styles): ~45-60 seconds total (due to parallel processing)
- Total time with 3 captions: ~1-2 minutes

### Timeout Fallback
- If individual caption times out after 45 seconds: Uses diverse fallback caption
- If overall generation times out after 4 minutes: Uses emergency fallback for all captions
- Fallback captions now have much more variety, especially for romantic style

## Benefits

1. **Better Success Rate**: More time means higher chance of successful AI generation
2. **Higher Quality**: AI has more time to generate unique, creative captions
3. **Less Repetition**: Increased fallback variety means different captions even on timeout
4. **Multiple Caption Support**: Can reliably generate 3-5 captions without premature timeouts
5. **Better Romantic Captions**: Significantly improved variety in romantic category

## Testing Recommendations

1. Test with 1-2 captions (should complete quickly, ~30-60 seconds)
2. Test with 3-4 captions (should complete within 2-3 minutes)
3. Test with romantic style multiple times to verify variety
4. Test with slow network to ensure timeout fallbacks work properly
5. Test in Bangla to ensure no repetition in romantic captions

## Performance Notes

- Parallel processing means multiple captions don't add linearly to total time
- Most generations should complete well before timeout limits
- Timeouts are safety nets, not the expected completion time
- Fallback captions provide instant results if AI generation fails
