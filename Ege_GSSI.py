import sys
# sys.path.append("C:\\Users\\yihan14\\Box\\GPR Team\\HeatmapTool")
# sys.path.append("C:\\Users\\yihan14\\Box\\GPR Team\\HeatmapTool\\readgssi\\readgssi")
from readgssi import readgssi
def read_dzt(filename):
    try:
        readgssi.readgssi(infile=filename, outfile=filename+'.csv', frmt='csv')
    except Exception as e:
        sys.stderr.write("Error during DZT file processing: " + str(e) + "\n")
        return None
    return filename + '.csv'

if __name__ == '__main__':
    original_path = ' '.join(sys.argv[1:])
    print("Original path: " + original_path)
    x = original_path
    result = read_dzt(original_path)
    if result:
        print("Processing completed successfully, output file:", result)
    else:
        print("Processing failed.")
    sys.stdout.write(str(read_dzt(x)))