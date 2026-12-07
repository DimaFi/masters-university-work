function task03(visible)
% Adams and BDF integration of the stiff system for variant 14.
if nargin < 1, visible = 'on'; end
out = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~exist(out, 'dir'), mkdir(out); end

A = [0.01, 1, -0.01, 0.01; ...
    -1, -0.7, 0.01, -0.01; ...
    140, -230, 780, 1e5; ...
    870, 350, -1e5, -1e5];
t = linspace(0, 25, 201)';
y0 = zeros(4, 1);
rtol = 1e-3;
atol = 1e-6;
rhs = @(time, y) system_rhs(time, y, A);
jac = @(~, y) A+nonlinear_jacobian(y);
if exist('OCTAVE_VERSION', 'builtin')
    [adams, bdf, timeAdams, timeBdf] = octave_solvers(rhs, jac, t, y0, rtol, atol);
    engine = 'GNU Octave';
    versionNumber = OCTAVE_VERSION;
    adamsName = 'LSODE (Adams)';
    bdfName = 'LSODE (BDF)';
else
    opts = odeset('RelTol', rtol, 'AbsTol', atol);
    tic;
    [ta, adams] = ode113(rhs, t, y0, opts);
    timeAdams = toc;
    tic;
    [tb, bdf] = ode15s(rhs, t, y0, odeset(opts, 'BDF', 'on', 'Jacobian', jac));
    timeBdf = toc;
    assert(isequal(ta, t) && isequal(tb, t), 'Integration did not reach all output times.');
    engine = 'MATLAB';
    versionNumber = version('-release');
    adamsName = 'ode113';
    bdfName = 'ode15s (BDF)';
end
assert(isequal(size(adams), [numel(t), 4]) && isequal(size(bdf), size(adams)));
assert(all(isfinite([adams(:); bdf(:)])), 'Nonfinite solution.');
deviation = abs(adams(:, 1)-bdf(:, 1));
[maximum, where] = max(deviation);
speedup = timeAdams/max(timeBdf, eps);

csv = fopen(fullfile(out, 'solution.csv'), 'w');
fprintf(csv, 't,y1_adams,y1_bdf,absolute_difference\n');
fprintf(csv, '%.8g,%.13g,%.13g,%.13g\n', [t, adams(:,1), bdf(:,1), deviation].');
fclose(csv);
tex = fopen(fullfile(out, 'values.tex'), 'w');
fprintf(tex, '\\newcommand{\\odeengine}{%s %s}\n', engine, versionNumber);
fprintf(tex, '\\newcommand{\\adamsmethod}{\\texttt{%s}}\n', adamsName);
fprintf(tex, '\\newcommand{\\bdfmethod}{\\texttt{%s}}\n', bdfName);
fprintf(tex, '\\newcommand{\\timeadams}{\\num{%.5g}}\n', timeAdams);
fprintf(tex, '\\newcommand{\\timebdf}{\\num{%.5g}}\n', timeBdf);
fprintf(tex, '\\newcommand{\\speedup}{\\num{%.4g}}\n', speedup);
fprintf(tex, '\\newcommand{\\odemaxerror}{\\num{%.4e}}\n', maximum);
fprintf(tex, '\\newcommand{\\odemaxerrortime}{%.3f}\n', t(where));
fprintf(tex, '\\newcommand{\\finaladams}{%.8f}\n', adams(end, 1));
fprintf(tex, '\\newcommand{\\finalbdf}{%.8f}\n', bdf(end, 1));
fclose(tex);

fig = figure('Visible', visible, 'Color', 'w', 'Position', [100 100 880 620]);
if ~exist('OCTAVE_VERSION', 'builtin') && exist('theme', 'file') == 2
    theme(fig, 'light');
end
if exist('OCTAVE_VERSION', 'builtin') && strcmp(visible, 'off')
    graphics_toolkit(fig, 'gnuplot');
end
subplot(2, 1, 1);
plot(t, adams(:, 1), '-', t, bdf(:, 1), '--', 'LineWidth', 1.5);
legend('Adams', 'BDF', 'Location', 'southeast');
xlim([0 25]); ylabel('y_1(t)'); grid on;
subplot(2, 1, 2);
plot(t, deviation, 'LineWidth', 1.25);
xlim([0 25]); xlabel('t'); ylabel('Absolute difference'); grid on;
file = fullfile(out, 'ode-comparison.jpg');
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
if strcmp(visible, 'off'), close(fig); end
fprintf('%s %s: %s %.5g s, %s %.5g s; speedup %.4g; max difference %.4e\n', ...
    engine, versionNumber, adamsName, timeAdams, bdfName, timeBdf, speedup, maximum);
end

function dy = system_rhs(t, y, A)
e = exp(-t);
forcing = [e; 1/sqrt(1+e); 0; 0];
nonlinear = [0.02*(log1p(y(1)^2)-log1p(y(2)^2)); 0.02*y(1)*y(2); ...
    -3*y(2)*y(4); 2*y(1)*y(3)];
dy = A*y+forcing+nonlinear;
end

function J = nonlinear_jacobian(y)
J = [0.04*y(1)/(1+y(1)^2), -0.04*y(2)/(1+y(2)^2), 0, 0; ...
    0.02*y(2), 0.02*y(1), 0, 0; ...
    0, -3*y(4), 0, -3*y(2); ...
    2*y(3), 0, 2*y(1), 0];
end

function [adams, bdf, timeAdams, timeBdf] = octave_solvers(rhs, jac, t, y0, rtol, atol)
keys = {'relative tolerance', 'absolute tolerance', 'step limit', 'integration method'};
saved = cell(size(keys));
for k = 1:numel(keys), saved{k} = lsode_options(keys{k}); end
restore = onCleanup(@() restore_lsode(keys, saved));
lsode_options('relative tolerance', rtol);
lsode_options('absolute tolerance', atol);
lsode_options('step limit', 1000000);
lsode_options('integration method', 'adams');
tic;
[adams, statusAdams, msgAdams] = lsode(@(y, time) rhs(time, y), y0, t);
timeAdams = toc;
assert(statusAdams == 2, '%s', msgAdams);
lsode_options('integration method', 'bdf');
tic;
[bdf, statusBdf, msgBdf] = lsode({@(y, time) rhs(time, y), @(y, time) jac(time, y)}, y0, t);
timeBdf = toc;
assert(statusBdf == 2, '%s', msgBdf);
end

function restore_lsode(keys, saved)
for k = 1:numel(keys), lsode_options(keys{k}, saved{k}); end
end
