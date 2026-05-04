function data = preprocess(filename)
% PREPROCESS  Load a .CSV produced by readgssi from a .DZT GPR file and
% return the mean-centered trace matrix.
%
% Fast version: readmatrix + vectorized row mean subtraction.
% Output shape: [Ntraces x Nsamples], each row zero-mean.

    raw = readmatrix(filename, 'NumHeaderLines', 2);   % skip 2 header rows
    data = raw(:, 2:end).';                             % drop index column, transpose
    data = data - mean(data, 2);                        % vectorized row-wise centering
end
