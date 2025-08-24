clc;
clear;
% Integrantes:
% Randall Bolaños López
% Christopher Rodríguez Cordero
% II Semestre 2025


% --- Función para obtener entrada del usuario con validación ---
function [VS, VR, VZL, R] = get_user_input()
  while true
    VS = input('Ingrese el valor de |V_S| [V]: ');
    VR = input('Ingrese el valor de |V_R| [V]: ');
    VZL = input('Ingrese el valor de |V_ZL| [V]: ');
    R  = input('Ingrese el valor de R [Ohm](Note que este R no forma parte de ZL): ');

    if VS <= 0 || VR <= 0 || VZL <= 0 || R <= 0
      fprintf('Todos los valores deben ser positivos y R > 0.\n');
      continue;
    endif

    if VS > VR + VZL
      fprintf('Error: debe cumplirse VS < VR + VZL. Intente nuevamente.\n');
      continue;
    endif

    break;
  endwhile
endfunction

% --- Calcular impedancia ZL (RC paralelo) ---
function ZL = calcular_impedancia(VS, VR, VZL, R)
  I = VR / R;               % Corriente de referencia
  % Ley de cosenos para el ángulo
  cos_alpha = (VS^2 - VR^2 - VZL^2) / (2 * VR * VZL);
  cos_alpha = max(-1, min(1, cos_alpha));  % limitar errores numéricos
  alpha = acos(cos_alpha);
  % RC paralelo → ángulo negativo
  VZL_f = VZL * exp(-1i * alpha);
  ZL = VZL_f / I;
endfunction

% --- Graficar diagrama fasorial con círculos ---
function crear_digrama_fasorial(VS, VR, VZL, ZL)
  figure;
  hold on;
  axis equal;
  grid on;

  % Círculos de magnitud
  theta = linspace(0, 2*pi, 200);
  plot(VR*cos(theta), VR*sin(theta), 'g--', 'LineWidth', 1.2);       % VR
  plot(VS + VZL*cos(theta), VZL*sin(theta), 'b--', 'LineWidth', 1.2); % VZL

  % Dibujar fasores con flechas más pequeñas
  quiver(0,0, VR, 0, 0, 'g', 'LineWidth', 2, 'MaxHeadSize',0.05, 'AutoScale','off');  % VR
  quiver(VS,0, -VZL, 0, 0, 'b', 'LineWidth', 2, 'MaxHeadSize',0.05, 'AutoScale','off'); % VZL
  quiver(0,0, VS, 0, 0, 'r', 'LineWidth', 2, 'MaxHeadSize',0.05, 'AutoScale','off');  % VS

  % Magnitud y ángulo de ZL
  ZL_mag = abs(ZL);
  ZL_ang = angle(ZL) * 180 / pi;2

  % Mostrar resultados en el gráfico
  str = {['V_S = ', num2str(VS,'%.2f'), ' V'], ...
         ['V_R = ', num2str(VR,'%.2f'), ' V'], ...
         ['V_ZL = ', num2str(VZL,'%.2f'), ' V'], ...
         ['Z_L = ', num2str(ZL_mag,'%.2f'), ' Ω ∠ ', num2str(ZL_ang,'%.2f'), '°']};

  xlim([-2*max([VS,VR,VZL]), 2*max([VS,VR,VZL])]);
  ylim([-2*max([VS,VR,VZL]), 2*max([VS,VR,VZL])]);
  xlabel('Real');
  ylabel('Imaginario');
  title('Diagrama Fasorial');
  legend('|V_R|','|V_ZL|','Location','Best');
  text(0.05*max([VS,VR,VZL]), 1.8*max([VS,VR,VZL]), str, 'FontSize', 11, 'BackgroundColor','w');
  hold off;
endfunction


% --- Programa principal ---
[VS, VR, VZL, R] = get_user_input();
ZL = calcular_impedancia(VS, VR, VZL, R);
fprintf('\nZ_L = %.4f Ω ∠ %.2f°\n', abs(ZL), angle(ZL)*180/pi);
crear_digrama_fasorial(VS, VR, VZL, ZL);

