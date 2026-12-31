package com.ecomer.location.util;

import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;

public final class TextNormalizerUtil {

    private static final Pattern DIACRITICS = Pattern.compile("\\p{InCombiningDiacriticalMarks}+");
    private static final Pattern MULTI_SPACE = Pattern.compile("\\s+");

    private TextNormalizerUtil() {}

    public static String normalizeSearch(String input) {
        if (input == null || input.isBlank()) {
            return "";
        }
        String replaced = input.replace('đ', 'd').replace('Đ', 'D');
        String decomposed = Normalizer.normalize(replaced, Normalizer.Form.NFD);
        String stripped = DIACRITICS.matcher(decomposed).replaceAll("");
        String cleaned = stripped.toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9\\s]", " ");
        return MULTI_SPACE.matcher(cleaned).replaceAll(" ").trim();
    }

    public static String joinSearch(String... parts) {
        StringBuilder sb = new StringBuilder();
        for (String p : parts) {
            if (p != null && !p.isBlank()) {
                if (!sb.isEmpty()) sb.append(' ');
                sb.append(normalizeSearch(p));
            }
        }
        return sb.toString().trim();
    }
}
