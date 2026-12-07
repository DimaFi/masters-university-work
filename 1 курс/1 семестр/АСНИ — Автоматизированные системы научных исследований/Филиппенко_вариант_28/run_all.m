function run_all(visible)
% From the project root: run_all or run_all('off') for batch mode.
if nargin < 1, visible = 'on'; end
root = fileparts(mfilename('fullpath'));
originalPath = path;
restore = onCleanup(@() path(originalPath));
for n = 1:4
    addpath(fullfile(root, sprintf('%s_%02d', 'Задание', n), 'matlab'));
end
task01;
task02(visible);
task03(visible);
task04(visible);
end
