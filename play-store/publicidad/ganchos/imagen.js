/* Va después de motor.js y gancho.js. Pone el pie y ayuda a colocar el celular. */
M.$(".lienzo").insertAdjacentHTML("beforeend", `<div class="pie"><div class="g"><div><img src="../../../gavilan_app/assets/hawk/gavilan.png" alt=""><div><b>Gavilán</b><span>Pruébala gratis</span></div></div><div class="wa">${M.iconoWa}997 128 8373</div></div>
<div class="a"><i>Un proyecto de</i><img src="../diseno/argon/logo-argon.svg" alt=""><b>ARGON <em>SCY</em></b></div></div>`);
M.foto = (pantalla, fx, fy, X, Y, s, r = 0, extra = "") => {
  M.tel("tel", [pantalla], [], extra); M.pantallas("tel", 0, [[0, pantalla]]); M.cam("tel", 0, [{ t: 0, fx, fy, X, Y, s, r }]);
};
