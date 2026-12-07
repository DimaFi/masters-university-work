function task04(visible)
% Variant 3: modified Burgers equation with Dirichlet conditions.
if nargin < 1, visible = 'on'; end
out = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~exist(out, 'dir'), mkdir(out); end

R = 10;
a = 0.5;
x = 0.05*(0:20);
t = [0.1*(0:10), 1+0.2*(1:10), 3.5:0.5:5]';
exact = zeros(numel(t), numel(x));
for k = 1:numel(t)
    exact(k, :) = phi_at_time(x+a, t(k), R);
end

opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-10);
usedPdepe = exist('OCTAVE_VERSION', 'builtin') == 0;
if usedPdepe
    u = pdepe(0, @pde_terms, @(~) 0, @boundary_conditions, x, t, opts);
else
    % The method of lines on the prescribed spatial grid.
    [tout, interior] = ode15s(@interior_rhs, t, zeros(numel(x)-2, 1), opts);
    assert(numel(tout) == numel(t) && max(abs(tout-t)) < 1e-12);
    u = [exact(:, 1), interior, exact(:, end)];
end
assert(isequal(size(u), size(exact)) && all(isfinite(u(:))));

err = abs(u-exact);
maxByTime = max(err, [], 2);
rmsByTime = sqrt(mean(err.^2, 2));
[maxError, index] = max(err(:));
[tIndex, xIndex] = ind2sub(size(err), index);
fprintf('Max error %.8g at x=%.2f, t=%.1f; RMS %.8g\n', ...
    maxError, x(xIndex), t(tIndex), sqrt(mean(err(2:end, :).^2, 'all')));

[X, T] = meshgrid(x, t(2:end));
numeric = u(2:end, :).';
reference = exact(2:end, :).';
absolute = err(2:end, :).';
X = X.';
T = T.';
csv = fopen(fullfile(out, 'comparison.csv'), 'w');
fprintf(csv, 't,x,numerical,exact,absolute_error\n');
fprintf(csv, '%.1f,%.2f,%.13g,%.13g,%.13g\n', ...
    [T(:), X(:), numeric(:), reference(:), absolute(:)].');
fclose(csv);
tex = fopen(fullfile(out, 'values.tex'), 'w');
if usedPdepe
    fprintf(tex, '\\PdepeResulttrue\n');
end
fprintf(tex, '\\newcommand{\\pdemaxerror}{\\num{%.4e}}\n', maxError);
fprintf(tex, '\\newcommand{\\pdermserror}{\\num{%.4e}}\n', sqrt(mean(absolute(:).^2)));
fprintf(tex, '\\newcommand{\\pdeerrort}{%.1f}\n', t(tIndex));
fprintf(tex, '\\newcommand{\\pdeerrorx}{%.2f}\n', x(xIndex));
fprintf(tex, '\\newcommand{\\pderows}{%%\n');
rows = [t(2:13), maxByTime(2:13), rmsByTime(2:13), ...
        t(14:25), maxByTime(14:25), rmsByTime(14:25)];
fprintf(tex, '%.1f & \\num{%.3e} & \\num{%.3e} & %.1f & \\num{%.3e} & \\num{%.3e} \\\\ \n', rows.');
fprintf(tex, '}\n');
fclose(tex);

fig = figure('Visible', visible, 'Color', 'w', 'Position', [100 100 870 535]);
if ~exist('OCTAVE_VERSION', 'builtin') && exist('theme', 'file') == 2
    theme(fig, 'light');
end
if exist('OCTAVE_VERSION', 'builtin') && strcmp(visible, 'off')
    graphics_toolkit(fig, 'gnuplot');
end
surf(x, t, u);
view(-38, 29); xlabel('x'); ylabel('t'); zlabel('u(x,t)');
colorbar; grid on;
save_graph(fig, fullfile(out, 'pde-surface.jpg'));
if strcmp(visible, 'off'), close(fig); end

fig = figure('Visible', visible, 'Color', 'w', 'Position', [100 100 885 350]);
if ~exist('OCTAVE_VERSION', 'builtin') && exist('theme', 'file') == 2
    theme(fig, 'light');
end
if exist('OCTAVE_VERSION', 'builtin') && strcmp(visible, 'off')
    graphics_toolkit(fig, 'gnuplot');
end
hold on;
colors = lines(3);
indices = find(ismember(t, [0.5, 2, 5]));
profileHandles = cell(1, numel(indices));
labels = cell(size(profileHandles));
for k = 1:numel(indices)
    jj = indices(k);
    profileHandles{k} = plot(x, exact(jj, :), '-', 'Color', colors(k, :), 'LineWidth', 1.4);
    plot(x, u(jj, :), 'o', 'Color', colors(k, :), 'MarkerSize', 3.5, ...
        'HandleVisibility', 'off');
    labels{k} = sprintf('t = %.1f', t(jj));
end
xlabel('x'); ylabel('u(x,t)'); grid on;
legend([profileHandles{:}], labels, 'Location', 'northeast');
save_graph(fig, fullfile(out, 'pde-profiles.jpg'));
if strcmp(visible, 'off'), close(fig); end

    function [c, flux, source] = pde_terms(~, time, value, gradient)
        c = 1+exp(-time);
        flux = gradient/R;
        source = -value*gradient;
    end

    function [pl, ql, pr, qr] = boundary_conditions(xl, ul, xr, ur, time)
        pl = ul-phi_at_time(xl+a, time, R);
        pr = ur-phi_at_time(xr+a, time, R);
        ql = 0;
        qr = 0;
    end

    function derivative = interior_rhs(time, values)
        h = x(2)-x(1);
        full = [phi_at_time(a, time, R); values; phi_at_time(1+a, time, R)];
        ux = (full(3:end)-full(1:end-2))/(2*h);
        uxx = diff(full, 2)/h^2;
        derivative = (uxx/R-values.*ux)/(1+exp(-time));
    end
end

function value = phi_at_time(z, t, R)
if t <= 0
    value = zeros(size(z));
    return;
end
tau = log1p(expm1(t)/2);
scale = sqrt(R/tau)/2;
first = erfc((z-tau)*scale);
value = first./(first+exp(R*(2*z-tau)/4).*erf(z*scale));
end

function save_graph(fig, file)
if exist('OCTAVE_VERSION', 'builtin')
    print(fig, file, '-djpeg', '-r160');
else
    drawnow;
    temporaryFile = [tempname '.jpg'];
    exportgraphics(fig, temporaryFile, 'Resolution', 160, 'BackgroundColor', 'white');
    cleanup = onCleanup(@() delete(temporaryFile));
    [saved, message] = copyfile(temporaryFile, file, 'f');
    assert(saved, '%s', message);
end
end
