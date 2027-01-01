%% CIE 337 - Final Project, Part I: PCM simulator (main script)
% Choice 1 runs the four test cases of the assignment (20 figures).
% Choice 2 asks for an arbitrary m(t), fs, mu, L, mp and line code (5 figures).
clear; close all; clc;

choice = input('1 = run the 4 test cases,  2 = enter my own parameters  [1]: ');
if isempty(choice), choice = 1; end

if choice == 1
    m = @(t) 5*cos(2*pi*10*t);
    T = 2;                                    % signal duration (s)
    %         fs   mu   L  mp  line code
    cases = { 40,   0,  8, 5, 'unipolar-nrz'
              20,   0, 32, 5, 'polar-nrz'
              20, 100, 32, 5, 'manchester'
              15,   0, 16, 5, 'unipolar-nrz' };
    for c = 1:size(cases,1)
        run_pcm_case(m, cases{c,1}, cases{c,2}, cases{c,3}, cases{c,4}, ...
                     cases{c,5}, T, sprintf('Case %d',c), 'PCM_Results');
    end
else
    s = input('m(t), for example 5*cos(2*pi*10*t) + sin(2*pi*3*t):  ', 's');
    s = strrep(strrep(strrep(s,'.*','*'),'./','/'),'.^','^');    % accept both styles
    s = strrep(strrep(strrep(s,'*','.*'),'/','./'),'^','.^');    % element-wise
    m  = str2func(['@(t) ' s]);
    T  = input('Signal duration T in seconds: ');
    fs = input('Sampling frequency fs in Hz: ');
    mu = input('mu (0 = uniform mid-rise, >0 = mu-law): ');
    L  = input('Number of levels L: ');
    mp = input('Peak quantization level mp: ');
    k  = input('Line code: 1 = unipolar NRZ, 2 = polar NRZ, 3 = Manchester: ');
    names = {'unipolar-nrz','polar-nrz','manchester'};
    run_pcm_case(m, fs, mu, L, mp, names{k}, T, 'User case', 'PCM_Results');
end
fprintf('\nFinished. Figures are saved in the folder PCM_Results.\n');
