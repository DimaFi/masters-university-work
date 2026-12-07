function task02(visible)
% FFT of the clean and noisy signals for variant 14.
if nargin < 1, visible = 'on'; end
out = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~exist(out, 'dir'), mkdir(out); end

dt = 0.01;
N = 10000;
L = 2*N+1;
t = (0:L-1)*dt;
omega1 = 48;
omega2 = 163;
A1 = 1;
A2 = 0.75;
clean = A1*log((5+4*cos(omega1*t))/3)/log(3) + A2*sin(omega2*t);

previousRng = rng;
rng(28, 'twister');
noise = (A1+A2)*randn(size(t));
rng(previousRng);
noisy = clean+noise;

dw = 2*pi/(L*dt);
omega = (0:N)*dw;
cleanAmplitude = spectrum(clean, N);
noisyAmplitude = spectrum(noisy, N);
frequencies = sort([omega1*(1:6), omega2]);
peaks = zeros(numel(frequencies), 5);
for j = 1:numel(frequencies)
    near = find(abs(omega-frequencies(j)) <= 2*dw);
    [cleanPeak, cleanIndex] = max(cleanAmplitude(near));
    [noisyPeak, noisyIndex] = max(noisyAmplitude(near));
    peaks(j, :) = [frequencies(j), omega(near(cleanIndex)), cleanPeak, ...
        omega(near(noisyIndex)), noisyPeak];
end

csv = fopen(fullfile(out, 'spectra.csv'), 'w');
fprintf(csv, 'omega_rad_s,clean_amplitude,noisy_amplitude\n');
fprintf(csv, '%.12g,%.12g,%.12g\n', [omega; cleanAmplitude; noisyAmplitude]);
fclose(csv);
tex = fopen(fullfile(out, 'values.tex'), 'w');
fprintf(tex, '\\newcommand{\\domega}{%.6f}\n', dw);
fprintf(tex, '\\newcommand{\\noiserms}{%.4f}\n', sqrt(mean(noise.^2)));
fprintf(tex, '\\newcommand{\\peakrows}{%%\n');
fprintf(tex, '%d & %.3f & %.4f & %.3f & %.4f \\\\ \n', peaks.');
fprintf(tex, '}\n');
fclose(tex);

draw_spectrum(omega, cleanAmplitude, 'Clean signal', 'clean-spectrum.jpg', out, visible);
draw_spectrum(omega, noisyAmplitude, 'Noisy signal', 'noisy-spectrum.jpg', out, visible);
fprintf('omega nominal | clean peak omega/ampl. | noisy peak omega/ampl.\n');
fprintf('%10d %15.3f %10.4f %15.3f %10.4f\n', peaks.');
end

function amplitude = spectrum(signal, N)
transform = fft(signal);
amplitude = abs(transform(1:N+1))/numel(signal);
amplitude(2:end) = 2*amplitude(2:end);  % Odd L: only DC is unpaired.
end

function draw_spectrum(omega, amplitude, titleText, filename, out, visible)
fig = figure('Visible', visible, 'Color', 'w', 'Position', [100 100 900 390]);
if ~exist('OCTAVE_VERSION', 'builtin') && exist('theme', 'file') == 2
    theme(fig, 'light');
end
if exist('OCTAVE_VERSION', 'builtin') && strcmp(visible, 'off')
    graphics_toolkit(fig, 'gnuplot');
end
plot(omega, amplitude, 'Color', [0.09 0.32 0.60], 'LineWidth', 1);
grid on;
xlim([0 pi/0.01]);
xlabel('Angular frequency (rad/s)');
ylabel('One-sided amplitude');
title(titleText);
file = fullfile(out, filename);
if exist('OCTAVE_VERSION', 'builtin')
    print(fig, file, '-djpeg', '-r165');
else
    drawnow;
    temporaryFile = [tempname '.jpg'];
    exportgraphics(fig, temporaryFile, 'Resolution', 165, 'BackgroundColor', 'white');
    cleanup = onCleanup(@() delete(temporaryFile));
    [saved, message] = copyfile(temporaryFile, file, 'f');
    assert(saved, '%s', message);
end
if strcmp(visible, 'off'), close(fig); end
end
