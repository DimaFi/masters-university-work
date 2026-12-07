function task01
% Ten eigenvalues closest to 40 for variant 14.
out = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~exist(out, 'dir'), mkdir(out); end

N = 100000;
m = 10;
sigma = 40;
k = (1:N)';
unit = ones(N, 1);
A = spdiags([10*(k+1-sqrt(k)), unit, -2i*unit, 1i*unit/4, -unit/4], ...
    [0 1 -1 2 -2], N, N);
A(N, 1) = 2i;
A(1, N) = -1;
assert(nnz(A) == 5*N-4);

opts = struct('tol', 1e-12, 'maxit', 1000, 'p', 40, 'v0', unit/sqrt(N));
[vectors, diagonal, flag] = eigs(A, m, sigma, opts);
assert(flag == 0, 'eigs did not converge.');
values = diag(diagonal);
[distance, order] = sort(abs(values-sigma));
values = values(order);
vectors = vectors(:, order);
residuals = zeros(m, 1);
for j = 1:m
    residuals(j) = norm(A*vectors(:, j)-values(j)*vectors(:, j))/norm(vectors(:, j));
end
assert(max(residuals) < 1e-8, 'Eigenpair residual is too large.');

rows = [(1:m)', real(values), imag(values), distance, residuals];
csv = fopen(fullfile(out, 'eigenvalues.csv'), 'w');
fprintf(csv, 'index,real,imaginary,distance_to_40,residual_2norm\n');
fprintf(csv, '%d,%.15g,%.15g,%.15g,%.15g\n', rows.');
fclose(csv);
tex = fopen(fullfile(out, 'values.tex'), 'w');
fprintf(tex, '\\newcommand{\\maxresidual}{\\num{%.3e}}\n', max(residuals));
fprintf(tex, '\\newcommand{\\eigenrows}{%%\n');
fprintf(tex, '%d & %.9f & %+.9f & %.9f & \\num{%.2e} \\\\ \n', rows.');
fprintf(tex, '}\n');
fclose(tex);

fprintf('N = %d, nnz(A) = %d\n', N, nnz(A));
fprintf(' #      Re(lambda)       Im(lambda)      |lambda-40|    Residual\n');
fprintf('%2d   %14.9f   %+14.9f   %14.9f   %.3e\n', rows.');
end
