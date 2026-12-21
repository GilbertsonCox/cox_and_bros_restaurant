const validator = require('validator');

const TG_PHONE_REGEX = /^[97]\d{7}$/;
const TG_COUNTRY_CODE = '228';

const securityAgent = {
  validatePhone(rawPhone) {
    if (!rawPhone || typeof rawPhone !== 'string') {
      return { valid: false, error: 'Numéro manquant ou invalide.' };
    }
    let clean = rawPhone.replace(/[^\d]/g, '');
    if (clean.startsWith(TG_COUNTRY_CODE)) {
      clean = clean.substring(TG_COUNTRY_CODE.length);
    }
    if (!TG_PHONE_REGEX.test(clean)) {
      return { valid: false, error: 'Format de numéro togolais invalide.' };
    }
    return { valid: true, normalized: `+${TG_COUNTRY_CODE}${clean}` };
  },

  validateEmail(rawEmail) {
    if (!rawEmail || !validator.isEmail(rawEmail, { require_tld: true })) {
      return { valid: false, error: 'Adresse email invalide.' };
    }
    const disposableDomains = ['yopmail.com', 'mailinator.com', 'tempmail.com'];
    const domain = rawEmail.split('@')[1]?.toLowerCase();
    if (disposableDomains.includes(domain)) {
      return { valid: false, error: 'Les emails jetables ne sont pas autorisés.' };
    }
    return { valid: true, normalized: rawEmail.toLowerCase().trim() };
  },

  isSuspicious(input) {
    if (typeof input !== 'string') return false;
    return /(SELECT|DROP|UNION|INSERT|UPDATE|DELETE|--|;|\/\*|\*\/|<script|javascript:)/i.test(input);
  },
};

module.exports = securityAgent;