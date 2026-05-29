use lightningcss::stylesheet::{MinifyOptions, ParserOptions, PrinterOptions, StyleSheet};
use magnus::{function, prelude::*, ExceptionClass, Error, RModule, Ruby};

/// Build a `LightningcssRb::Error` from any displayable error. Falls back to
/// StandardError if the custom class can't be resolved, so this never panics
/// across the FFI boundary.
fn error(message: impl std::fmt::Display) -> Error {
    let ruby = Ruby::get().unwrap();
    let class: ExceptionClass = ruby
        .class_object()
        .const_get::<_, RModule>("LightningcssRb")
        .and_then(|m| m.const_get("Error"))
        .unwrap_or_else(|_| ruby.exception_standard_error());
    Error::new(class, message.to_string())
}

/// Parse CSS into LightningCSS's AST, serialized as a JSON string.
fn parse(css: String) -> Result<String, Error> {
    let stylesheet = StyleSheet::parse(&css, ParserOptions::default()).map_err(error)?;
    serde_json::to_string(&stylesheet).map_err(error)
}

/// Serialize a JSON AST (as produced by `parse`) back to CSS.
fn to_css(ast_json: String, minify: bool) -> Result<String, Error> {
    let stylesheet: StyleSheet = serde_json::from_str(&ast_json).map_err(error)?;
    let res = stylesheet
        .to_css(PrinterOptions {
            minify,
            ..Default::default()
        })
        .map_err(error)?;
    Ok(res.code)
}

/// Parse, run the optimization pass, and print CSS. With `minify: true`
/// whitespace is also removed.
fn transform(css: String, minify: bool) -> Result<String, Error> {
    let mut stylesheet = StyleSheet::parse(&css, ParserOptions::default()).map_err(error)?;
    stylesheet.minify(MinifyOptions::default()).map_err(error)?;
    let res = stylesheet
        .to_css(PrinterOptions {
            minify,
            ..Default::default()
        })
        .map_err(error)?;
    Ok(res.code)
}

#[magnus::init]
fn init(ruby: &Ruby) -> Result<(), Error> {
    let module = ruby.define_module("LightningcssRb")?;
    module.define_error("Error", ruby.exception_standard_error())?;
    module.define_singleton_method("_parse", function!(parse, 1))?;
    module.define_singleton_method("_to_css", function!(to_css, 2))?;
    module.define_singleton_method("_transform", function!(transform, 2))?;
    Ok(())
}
