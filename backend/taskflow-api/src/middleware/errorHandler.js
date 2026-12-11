/**
 * Tanimli olmayan endpoint istekleri icin 404 yaniti doner.
 */
export function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    message: `İstek yapılan endpoint bulunamadı: ${req.method} ${req.originalUrl}`,
  });
}

/**
 * Merkezi hata yakalama middleware'i.
 */
export function errorHandler(err, req, res, next) {
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return res.status(400).json({
      success: false,
      message: 'Geçersiz JSON formatı gönderildi.',
    });
  }

  console.error('Beklenmeyen sunucu hatası:', err);
  return res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Sunucu iç hatası oluştu.',
  });
}
