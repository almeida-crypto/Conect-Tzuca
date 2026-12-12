/* Gavilán · Interacciones ligeras (sin librerías externas, sin cookies ni rastreadores) */
(function () {
  "use strict";

  var pasos = [
    {
      id: "cobrar",
      nombre: "Cobrar",
      celular: "img/app/celular-cobrar.webp",
      celularAlt: "Pantalla de Cobrar en Gavilán: catálogo rápido de productos y botón Cobrar en verde",
      compu: "img/app/compu-cobrar.webp",
      compuAlt: "Gavilán en computadora mostrando la pantalla de Cobrar con la cuenta a la derecha y atajos de teclado"
    },
    {
      id: "inventario",
      nombre: "Inventario",
      celular: "img/app/celular-inventario.webp",
      celularAlt: "Pantalla de Inventario en Gavilán con existencias, avisos de productos por acabarse y botón Contar",
      compu: "img/app/compu-inventario.webp",
      compuAlt: "Gavilán en computadora mostrando el inventario completo con barras de existencia y productos por acabarse"
    },
    {
      id: "fiados",
      nombre: "Fiados",
      celular: "img/app/celular-fiados.webp",
      celularAlt: "Pantalla de Fiados en Gavilán con lista de clientes, saldo pendiente, botón Abonar y aviso por WhatsApp",
      compu: "img/app/compu-fiados.webp",
      compuAlt: "Gavilán en computadora mostrando el total fiado y la lista de clientes con cuentas abiertas"
    },
    {
      id: "caja",
      nombre: "Caja",
      celular: "img/app/celular-caja.webp",
      celularAlt: "Pantalla de Corte de hoy en Gavilán con efectivo en caja, ventas por método de pago y ganancia del turno",
      compu: "img/app/compu-caja.webp",
      compuAlt: "Gavilán en computadora mostrando el corte del día, gastos, ventas totales y ganancia del turno"
    }
  ];

  var mediaReducir = window.matchMedia("(prefers-reduced-motion: reduce)");
  var mediaCelular = window.matchMedia("(max-width: 767px)");

  function prefiereQuietud() {
    return mediaReducir.matches;
  }

  /* ------------------------------------------------------------------------
     1. Aparición suave al hacer scroll (IntersectionObserver)
     ------------------------------------------------------------------------ */
  var elementosRevelar = document.querySelectorAll(".revelar");

  if (!prefiereQuietud() && "IntersectionObserver" in window && elementosRevelar.length) {
    document.documentElement.classList.add("js-anim");

    var observador = new IntersectionObserver(
      function (entradas) {
        entradas.forEach(function (entrada) {
          if (entrada.isIntersecting) {
            entrada.target.classList.add("visible");
            observador.unobserve(entrada.target);
          }
        });
      },
      { threshold: 0.12, rootMargin: "0px 0px -32px 0px" }
    );

    elementosRevelar.forEach(function (el) {
      observador.observe(el);
    });
  } else {
    elementosRevelar.forEach(function (el) {
      el.classList.add("visible");
    });
  }

  /* ------------------------------------------------------------------------
     2. Recorrido por la app + sincronía con la vista de computadora
     ------------------------------------------------------------------------ */
  var tabs = Array.prototype.slice.call(document.querySelectorAll('[role="tab"][data-paso]'));
  var paneles = Array.prototype.slice.call(document.querySelectorAll('[role="tabpanel"]'));
  var compuChips = Array.prototype.slice.call(document.querySelectorAll("[data-compu-paso]"));
  var imgCelular = document.getElementById("recorrido-img");
  var imgCompu = document.getElementById("compu-img");
  var contador = document.getElementById("recorrido-contador");
  var compuPie = document.getElementById("compu-pie");
  var btnAnterior = document.getElementById("paso-anterior");
  var btnSiguiente = document.getElementById("paso-siguiente");
  var escenaCelular = document.getElementById("recorrido-escena");
  var seccionRecorrido = document.getElementById("recorrido");

  if (!tabs.length || !imgCelular) {
    return;
  }

  var indiceActual = 0;
  var temporizadorAuto = null;
  var usuarioInteractuo = false;
  var recorridoVisible = false;

  function cambiarImagenSuave(imgEl, nuevaSrc, nuevoAlt, direccion) {
    if (!imgEl || imgEl.getAttribute("src") === nuevaSrc) {
      return;
    }

    if (prefiereQuietud()) {
      imgEl.src = nuevaSrc;
      imgEl.alt = nuevoAlt;
      return;
    }

    var claseSalida = direccion >= 0 ? "saliendo-izq" : "saliendo-der";
    var claseEntrada = direccion >= 0 ? "entrando-der" : "entrando-izq";

    clearTimeout(imgEl._animTimer);
    imgEl.classList.remove("saliendo-izq", "saliendo-der", "entrando-der", "entrando-izq");
    imgEl.classList.add(claseSalida);

    imgEl._animTimer = setTimeout(function () {
      imgEl.src = nuevaSrc;
      imgEl.alt = nuevoAlt;
      imgEl.classList.remove(claseSalida);
      imgEl.classList.add(claseEntrada);
      void imgEl.offsetWidth;
      imgEl.classList.remove(claseEntrada);
    }, 150);
  }

  function actualizarAutoVisual(activo) {
    tabs.forEach(function (tab, i) {
      tab.classList.remove("auto-activa");
      if (activo && i === indiceActual) {
        void tab.offsetWidth;
        tab.classList.add("auto-activa");
      }
    });
  }

  function detenerAuto() {
    if (temporizadorAuto) {
      clearInterval(temporizadorAuto);
      temporizadorAuto = null;
    }
    actualizarAutoVisual(false);
  }

  function marcarInteraccion() {
    usuarioInteractuo = true;
    detenerAuto();
  }

  function mostrarPaso(nuevoIndice, desdeUsuario) {
    var total = pasos.length;
    var indice = ((nuevoIndice % total) + total) % total;
    var direccion = indice >= indiceActual ? 1 : -1;

    if (indiceActual === total - 1 && indice === 0) {
      direccion = 1;
    } else if (indiceActual === 0 && indice === total - 1) {
      direccion = -1;
    }

    indiceActual = indice;
    var paso = pasos[indice];

    tabs.forEach(function (tab, i) {
      var seleccionado = i === indice;
      tab.setAttribute("aria-selected", seleccionado ? "true" : "false");
      tab.setAttribute("tabindex", seleccionado ? "0" : "-1");
      if (seleccionado && desdeUsuario && mediaCelular.matches && tab.scrollIntoView) {
        tab.scrollIntoView({ behavior: prefiereQuietud() ? "auto" : "smooth", block: "nearest", inline: "center" });
      }
    });

    paneles.forEach(function (panel) {
      panel.hidden = panel.id !== "panel-" + paso.id;
    });

    compuChips.forEach(function (chip) {
      chip.setAttribute("aria-pressed", chip.getAttribute("data-compu-paso") === paso.id ? "true" : "false");
    });

    cambiarImagenSuave(imgCelular, paso.celular, paso.celularAlt, direccion);
    cambiarImagenSuave(imgCompu, paso.compu, paso.compuAlt, direccion);

    if (contador) {
      contador.textContent = (indice + 1) + " de " + total + " · " + paso.nombre;
    }
    if (compuPie) {
      compuPie.textContent = "Vista de computadora · " + paso.nombre + " en Abarrotes Doña Mary";
    }
  }

  function intentarIniciarAuto() {
    detenerAuto();
    if (usuarioInteractuo || prefiereQuietud() || !mediaCelular.matches || !recorridoVisible) {
      return;
    }
    actualizarAutoVisual(true);
    temporizadorAuto = setInterval(function () {
      if (usuarioInteractuo || prefiereQuietud() || !mediaCelular.matches || !recorridoVisible) {
        detenerAuto();
        return;
      }
      mostrarPaso(indiceActual + 1, false);
      actualizarAutoVisual(true);
    }, 6000);
  }

  /* Eventos de pestañas (clic y teclado) */
  tabs.forEach(function (tab, i) {
    tab.addEventListener("click", function () {
      marcarInteraccion();
      mostrarPaso(i, true);
    });

    tab.addEventListener("keydown", function (e) {
      var destino = null;
      if (e.key === "ArrowRight") {
        destino = (i + 1) % pasos.length;
      } else if (e.key === "ArrowLeft") {
        destino = (i - 1 + pasos.length) % pasos.length;
      } else if (e.key === "Home") {
        destino = 0;
      } else if (e.key === "End") {
        destino = pasos.length - 1;
      }
      if (destino !== null) {
        e.preventDefault();
        marcarInteraccion();
        mostrarPaso(destino, true);
        tabs[destino].focus();
      }
    });
  });

  /* Botones anterior / siguiente debajo del celular */
  if (btnAnterior) {
    btnAnterior.addEventListener("click", function () {
      marcarInteraccion();
      mostrarPaso(indiceActual - 1, true);
    });
  }

  if (btnSiguiente) {
    btnSiguiente.addEventListener("click", function () {
      marcarInteraccion();
      mostrarPaso(indiceActual + 1, true);
    });
  }

  /* Selector de pantallas en la sección de computadora */
  compuChips.forEach(function (chip) {
    chip.addEventListener("click", function () {
      var id = chip.getAttribute("data-compu-paso");
      var idx = pasos.findIndex(function (p) { return p.id === id; });
      if (idx !== -1) {
        marcarInteraccion();
        mostrarPaso(idx, true);
      }
    });
  });

  /* Deslizar con el dedo en el celular del recorrido */
  if (escenaCelular) {
    var inicioX = 0;
    var inicioY = 0;

    escenaCelular.addEventListener("touchstart", function (e) {
      if (e.touches.length !== 1) return;
      inicioX = e.touches[0].clientX;
      inicioY = e.touches[0].clientY;
    }, { passive: true });

    escenaCelular.addEventListener("touchend", function (e) {
      if (!e.changedTouches.length) return;
      var dx = e.changedTouches[0].clientX - inicioX;
      var dy = e.changedTouches[0].clientY - inicioY;
      if (Math.abs(dx) > 42 && Math.abs(dx) > Math.abs(dy) * 1.2) {
        marcarInteraccion();
        mostrarPaso(dx < 0 ? indiceActual + 1 : indiceActual - 1, true);
      }
    }, { passive: true });
  }

  /* Detener auto-avance si la persona toca cualquier parte del recorrido o la página */
  var tablist = document.querySelector(".pestanas");
  if (tablist) {
    tablist.addEventListener("touchstart", marcarInteraccion, { passive: true });
  }
  document.addEventListener("pointerdown", function (e) {
    if (seccionRecorrido && seccionRecorrido.contains(e.target)) {
      marcarInteraccion();
    }
  }, { passive: true });

  /* Activar auto-avance solo cuando el recorrido está visible en celular */
  if ("IntersectionObserver" in window && seccionRecorrido) {
    var obsRecorrido = new IntersectionObserver(
      function (entradas) {
        recorridoVisible = Boolean(entradas[0] && entradas[0].isIntersecting);
        if (recorridoVisible) {
          intentarIniciarAuto();
        } else {
          detenerAuto();
        }
      },
      { threshold: 0.25 }
    );
    obsRecorrido.observe(seccionRecorrido);
  }

  function manejarCambioMedia() {
    if (prefiereQuietud()) {
      detenerAuto();
      document.documentElement.classList.remove("js-anim");
    } else {
      intentarIniciarAuto();
    }
  }

  if (mediaReducir.addEventListener) {
    mediaReducir.addEventListener("change", manejarCambioMedia);
    mediaCelular.addEventListener("change", manejarCambioMedia);
  }
})();

/* Movimiento extra: barra de lectura e inclinación con el mouse */
(function () {
  "use strict";

  var quieto = window.matchMedia("(prefers-reduced-motion: reduce)");

  /* Barra de avance de lectura */
  var barra = document.querySelector(".progreso-lectura");
  if (barra) {
    var pendiente = false;
    var actualizar = function () {
      pendiente = false;
      var raiz = document.documentElement;
      var recorrido = raiz.scrollHeight - raiz.clientHeight;
      barra.style.setProperty("--avance", recorrido > 0 ? Math.min(1, raiz.scrollTop / recorrido).toFixed(4) : 0);
    };
    window.addEventListener("scroll", function () {
      if (!pendiente) {
        pendiente = true;
        window.requestAnimationFrame(actualizar);
      }
    }, { passive: true });
    actualizar();
  }

  /* Inclinación suave de los dispositivos al mover el mouse (solo con mouse y sin "reducir movimiento") */
  var conMouse = window.matchMedia("(hover: hover) and (pointer: fine)");
  if (!conMouse.matches || quieto.matches) {
    return;
  }

  Array.prototype.forEach.call(document.querySelectorAll("[data-inclinar]"), function (el) {
    var cuadro = null;
    var marco = 0;

    el.addEventListener("pointerenter", function () {
      cuadro = el.getBoundingClientRect();
    });

    el.addEventListener("pointermove", function (e) {
      if (!cuadro) {
        cuadro = el.getBoundingClientRect();
      }
      var x = (e.clientX - cuadro.left) / cuadro.width - 0.5;
      var y = (e.clientY - cuadro.top) / cuadro.height - 0.5;
      window.cancelAnimationFrame(marco);
      marco = window.requestAnimationFrame(function () {
        el.style.setProperty("--incl-y", (x * 10).toFixed(2) + "deg");
        el.style.setProperty("--incl-x", (y * -8).toFixed(2) + "deg");
      });
    });

    el.addEventListener("pointerleave", function () {
      cuadro = null;
      window.cancelAnimationFrame(marco);
      el.style.setProperty("--incl-y", "0deg");
      el.style.setProperty("--incl-x", "0deg");
    });
  });
})();
