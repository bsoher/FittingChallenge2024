# imports
import gzip
import os
import shutil
import sys


# recursively move through folder structure and unzip files
def extract_files(save_path, path):
    if save_path == path: print('Working on: ', path.split('/')[-1])

    # recursively extract files from a directory
    if os.path.isdir(path):
        for item in os.listdir(path):
            extract_files(save_path, path + '/' + item)
    else:
        # place unzipped files in the save_path directory
        if path.endswith('.gz'):
            with gzip.open(path, 'rb') as f_in:
                with open(save_path + '/' + path.split('/')[-1].replace('.gz', ''), 'wb') as f_out:
                    shutil.copyfileobj(f_in, f_out)


if __name__ == '__main__':
    # run file to create unzipped files from the zipped files in the (sub...) subfolders
    # and place them at the subject folder level, e.g.
    # path/subject1/scans/101/NIFTI/file1.nii.gz -> save_path/subject1/file1.nii
    # path/subject1/scans/102/NIFTI/file2.nii.gz -> save_path/subject1/file2.nii
    # ...
    # path/subject2/scans/101/NIFTI/file1.nii.gz -> save_path/subject2/file1.nii
    # ...

    # paths: the data folder is the first argument, default is <repository>/data/
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
    path = os.path.join(path, '')   # path to the zipped folders/files, with trailing separator
    save_path = path                # see example above

    # get list of subjects
    subjects = [s for s in sorted(os.listdir(path)) if os.path.isdir(path + s)]

    # extract files and place unzipped files in the subject directory
    for subject in subjects:
        extract_files(save_path + subject, path + subject)


    # # if desired, remove the unzipped files again (by uncommenting the following code)
    # for subject in subjects:
    #     # remove zipped files
    #     for file in os.listdir(save_path + subject):
    #         if file.endswith('.nii'):
    #             os.remove(os.path.join(path, subject, file))
    #             print('Removed: ', os.path.join(path, subject, file))