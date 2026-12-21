const axios = require('axios');

async function verifyCaptcha(token, userIP) {
  const inDev = process.env.NODE_ENV !== 'production';

  if (inDev && token === 'dev-bypass') {
    return true;
  }

  if (!process.env.RECAPTCHA_SECRET_KEY) {
    if (inDev) return true; // pas de clé => on laisse passer en dev uniquement
    throw new Error('Captcha non configuré.');
  }

  if (!token) throw new Error('Jeton captcha manquant.');

  const response = await axios.post(
    `https://www.google.com/recaptcha/api/siteverify?secret=${process.env.RECAPTCHA_SECRET_KEY}&response=${token}&remoteip=${userIP}`
  );

  const { success, score } = response.data;
  if (!success || (typeof score === 'number' && score < 0.5)) {
    throw new Error('Vérification anti-robot échouée.');
  }
  return true;
}


module.exports = { verifyCaptcha };