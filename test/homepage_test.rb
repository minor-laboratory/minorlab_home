require "minitest/autorun"

class HomepageTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def built_page(path)
    File.read(File.join(ROOT, "_site", path))
  end

  def source(path)
    File.read(File.join(ROOT, path))
  end

  def test_korean_home_uses_editorial_homepage
    html = built_page("index.html")

    assert_includes html, '<body class="homepage">'
    assert_includes html, "Small habits."
    assert_includes html, 'id="apps-content"'
    assert_includes html, '/assets/css/home.css'
    assert_includes html, '/assets/js/home.js'
  end

  def test_english_home_uses_the_same_localized_structure
    html = built_page("en/index.html")

    assert_includes html, '<html lang="en">'
    assert_includes html, "Contact MinorLab"
    assert_includes html, 'href="/"'
    assert_includes html, 'id="apps-content"'
  end

  def test_mera_intro_has_the_same_signature_and_site_in_both_languages
    {"index.html" => "메라", "en/index.html" => "Mera"}.each do |page, name|
      html = built_page(page)
      assert_includes html, "<h3>#{name}</h3>"
      assert_includes html, 'data-mera-icon="/assets/images/mera-signature.png"'
      assert_includes html, 'data-mera-url="https://meralife.app/"'
      assert_includes html, 'src="/assets/images/mera-signature.png"'
      refute_match(/메라 로그|Mera Log/, html)
    end
    assert File.file?(File.join(ROOT, "_site/assets/images/mera-signature.png"))
  end

  def test_theme_is_applied_before_styles_and_exposed_as_a_control
    html = built_page("index.html")
    theme_script_position = html.index('localStorage.getItem("theme")')
    home_styles_position = html.index('/assets/css/home.css')

    refute_nil theme_script_position
    refute_nil home_styles_position
    assert_operator theme_script_position, :<, home_styles_position
    assert_includes html, 'id="theme-toggle"'
    assert_includes html, 'aria-pressed="false"'
  end

  def test_contact_cta_uses_the_studio_inquiry_address
    korean_html = built_page("index.html")
    english_html = built_page("en/index.html")

    assert_includes korean_html, 'href="mailto:hello@minorlab.com?subject=MinorLab%20%EB%AC%B8%EC%9D%98"'
    assert_includes english_html, 'href="mailto:hello@minorlab.com?subject=MinorLab%20inquiry"'
    assert_includes korean_html, "hello@minorlab.com"
  end

  def test_brand_mark_preserves_the_original_straight_banded_shape
    korean_html = built_page("index.html")
    home_css = source("assets/css/home.css")
    brand_mark = source("assets/images/brand-mark.svg")
    favicon = source("assets/images/favicon.svg")

    assert_includes korean_html, 'src="/assets/images/brand-mark.svg"'
    assert_includes korean_html, '<div class="home-hero-shape" aria-hidden="true"></div>'
    refute_includes korean_html, '<img class="home-hero-shape"'
    assert_includes home_css, "border-radius: 67% 33% 48% 52% / 34% 58% 42% 66%;"
    assert_includes home_css, "linear-gradient(145deg, #245bb5 0 52%, #18b7dc 52% 72%, #ff6b21 72%)"
    assert_includes home_css, "box-shadow: 18px 18px 0 var(--home-yellow);"
    assert_includes brand_mark, 'viewBox="0 0 64 64"'
    assert_includes brand_mark, '<linearGradient'
    assert_includes brand_mark, 'offset="52%"'
    assert_includes brand_mark, 'offset="72%"'
    assert_includes brand_mark, 'stroke-width="1.6"'
    assert_includes brand_mark, "#245BB5"
    assert_includes brand_mark, "#F5C443"
    assert_equal brand_mark, favicon
  end

  def test_home_assets_cover_theme_motion_and_fallback_apps
    css = source("assets/css/home.css")
    javascript = source("assets/js/home.js")

    assert_includes css, 'html[data-theme="dark"]'
    assert_includes css, "prefers-reduced-motion"
    assert_includes javascript, "IntersectionObserver"
    assert_includes javascript, 'localStorage.setItem("theme"'
    assert_includes built_page("index.html"), "메라 북스"
    assert_includes built_page("en/index.html"), "UpNow"
  end

  def test_google_analytics_is_configurable
    assert_includes source("_config.yml"), "google_analytics_measurement_id"
    head = source("_includes/head.html")
    assert_includes head, "site.google_analytics_measurement_id"
    assert_includes head, "googletagmanager.com/gtag/js"
    assert_includes head, "gtag('config'"
  end

  def test_home_metadata_uses_production_canonical_and_social_image
    html = built_page("index.html")

    assert_equal 1, html.scan('<meta property="og:title"').length
    assert_includes html, '<meta property="og:title" content="MinorLab">'
    assert_includes html, '<meta property="og:url" content="https://minorlab.com/">'
    assert_includes html, '<link rel="canonical" href="https://minorlab.com/">'
    assert_includes html, '<meta property="og:image" content="https://minorlab.com/assets/images/logo_square.png">'
    assert_includes html, '<meta name="twitter:image" content="https://minorlab.com/assets/images/logo_square.png">'
    assert_includes html, '<meta property="og:locale" content="ko_KR">'
    assert_includes html, '<link rel="alternate" hreflang="en" href="https://minorlab.com/en/">'
  end
end
