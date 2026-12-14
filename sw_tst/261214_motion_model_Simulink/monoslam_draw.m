function monoslam_draw(r, q)
% Desenha a camara durante a simulacao do modelo monoslam_cv.slx.
%   monoslam_draw('reset')  -> chamado no inicio de cada simulacao (StartFcn):
%                              as trajetorias anteriores ficam a cinzento.
%   monoslam_draw(r, q)     -> chamado em cada passo pelo bloco "draw camera".
persistent ax P hTraj

if ischar(r) || isempty(ax) || ~isgraphics(ax)
  f = findobj('Type', 'figure', 'Tag', 'monoslam_anim');
  if isempty(f)
    f = figure('Tag', 'monoslam_anim', 'Color', 'w', 'Name', 'MonoSLAM model');
    ax = axes(f);
    hold(ax, 'on'); grid(ax, 'on'); axis(ax, 'equal');
    xlabel(ax, 'x'); ylabel(ax, 'y'); zlabel(ax, 'z'); view(ax, 35, 25);
    plot3(ax, 0, 0, 0, 'ko', 'MarkerFaceColor', 'k');
  else
    ax = findobj(f, 'Type', 'axes');
    delete(findobj(ax, 'Tag', 'camaxes'));                    % apaga eixos antigos
    set(findobj(ax, 'Tag', 'traj'), 'Color', [0.75 0.75 0.75]); % trajetorias antigas a cinzento
  end
  P = zeros(3, 0);
  hTraj = plot3(ax, nan, nan, nan, 'k-', 'LineWidth', 2, 'Tag', 'traj');
  if ischar(r), return; end
end

r = double(r(:)); q = double(q(:));
P = [P r];
set(hTraj, 'XData', P(1,:), 'YData', P(2,:), 'ZData', P(3,:));

% eixos da camara nesta pose: x vermelho, y verde, z azul
R = q2R(q);
cols = 'rgb';
for a = 1:3
  d = 0.6 * R(:, a);
  quiver3(ax, r(1), r(2), r(3), d(1), d(2), d(3), 0, cols(a), 'LineWidth', 1, 'Tag', 'camaxes');
end
title(ax, sprintf('r = (%.2f, %.2f, %.2f)', r));
drawnow;
end

function R = q2R(q)
  % quaterniao [w x y z] -> matriz de rotacao (colunas = eixos da camara no mundo)
  w = q(1); x = q(2); y = q(3); z = q(4);
  R = [1-2*(y^2+z^2)  2*(x*y-w*z)    2*(x*z+w*y);
       2*(x*y+w*z)    1-2*(x^2+z^2)  2*(y*z-w*x);
       2*(x*z-w*y)    2*(y*z+w*x)    1-2*(x^2+y^2)];
end
