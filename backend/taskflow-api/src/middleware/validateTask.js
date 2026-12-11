export const VALID_PRIORITIES = ['low', 'medium', 'high'];
export const VALID_STATUSES = ['pending', 'in_progress', 'completed'];

function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

/**
 * Gorev olusturma (POST) ve guncelleme (PUT/PATCH) istekleri icin
 * alan dogrulamasi yapan Validation Middleware.
 */
export function validateTaskPayload(mode = 'create') {
  return function validateTask(req, res, next) {
    const body = req.body;
    if (!body || typeof body !== 'object' || Array.isArray(body)) {
      return res.status(400).json({
        success: false,
        message: 'Geçersiz istek gövdesi. JSON nesnesi gönderilmelidir.',
      });
    }

    const errors = [];

    if (mode === 'create') {
      if (!isNonEmptyString(body.title)) {
        errors.push('title alanı zorunludur ve boş olamaz.');
      }
      if (!isNonEmptyString(body.description)) {
        errors.push('description alanı zorunludur ve boş olamaz.');
      }
      if (!isNonEmptyString(body.priority) || !VALID_PRIORITIES.includes(body.priority)) {
        errors.push(
          `priority alanı zorunludur ve şu değerlerden biri olmalıdır: ${VALID_PRIORITIES.join(', ')}.`,
        );
      }
      if (!isNonEmptyString(body.assignee)) {
        errors.push('assignee alanı zorunludur ve boş olamaz.');
      }
      if (body.status !== undefined && !VALID_STATUSES.includes(body.status)) {
        errors.push(
          `status şu değerlerden biri olmalıdır: ${VALID_STATUSES.join(', ')}.`,
        );
      }
    } else {
      const updatableKeys = [
        'title',
        'description',
        'priority',
        'assignee',
        'status',
        'project',
      ];
      const hasAnyField = updatableKeys.some((key) => body[key] !== undefined);
      if (!hasAnyField) {
        errors.push('Güncellenecek en az bir alan gönderilmelidir.');
      }

      if (body.title !== undefined && !isNonEmptyString(body.title)) {
        errors.push('title alanı boş bırakılamaz.');
      }
      if (body.description !== undefined && !isNonEmptyString(body.description)) {
        errors.push('description alanı boş bırakılamaz.');
      }
      if (
        body.priority !== undefined &&
        !VALID_PRIORITIES.includes(body.priority)
      ) {
        errors.push(
          `priority şu değerlerden biri olmalıdır: ${VALID_PRIORITIES.join(', ')}.`,
        );
      }
      if (body.assignee !== undefined && !isNonEmptyString(body.assignee)) {
        errors.push('assignee alanı boş bırakılamaz.');
      }
      if (body.status !== undefined && !VALID_STATUSES.includes(body.status)) {
        errors.push(
          `status şu değerlerden biri olmalıdır: ${VALID_STATUSES.join(', ')}.`,
        );
      }
    }

    if (errors.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Doğrulama hatası (Validation Error).',
        errors,
      });
    }

    return next();
  };
}
