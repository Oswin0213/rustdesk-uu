// 仅用于原型预览的切换，不含任何真实业务逻辑
const show = (id) => {
  document.querySelectorAll('.screen').forEach((s) => s.classList.toggle('show', s.id === id));
  document.querySelectorAll('.nav').forEach((n) => n.classList.toggle('on', n.dataset.go === id));
  document.querySelectorAll('.proto-bar [data-screen]').forEach((b) => b.classList.toggle('on', b.dataset.screen === id));
};
document.querySelectorAll('[data-go]').forEach((el) => el.addEventListener('click', () => show(el.dataset.go)));
document.querySelectorAll('[data-screen]').forEach((el) => el.addEventListener('click', () => show(el.dataset.screen)));
document.getElementById('theme').addEventListener('click', () => document.documentElement.classList.toggle('dark'));
