#%%
import pandas as pd
import numpy as np
import itertools
from supp_functions import random_effect

#%%
# Load the data
def load_data():
    # Load the data
    data_conc = pd.read_excel('Literature_values.xlsx', sheet_name='Metabolite Concentrations')
    data_t2 = pd.read_excel('Literature_values.xlsx', sheet_name='Metabolite T2')

    return data_conc, data_t2

def create_concs_df(data_conc, tissues=['GM', 'WM'], units=['[ratio tCr]', '[IU]', '[mM]']):
    unique_metabs = np.unique(data_conc['Metabolite'])
    combinations = list(itertools.product(unique_metabs, tissues, units))
    final_data = []
    for metab, tissue, unit in combinations:
        df = data_conc[(data_conc['Metabolite'] == metab) & (data_conc['Tissue'] == tissue)]
        df = df[['Metabolite', 'Tissue', 'Number subjects', f'{unit} mean', f'{unit} std']]
        df = df.dropna().reset_index(drop=True)
        
        # Calculate weight per sample
        df['Weight'] = 1 / df[f'{unit} std']**2

        # Calculate the weighted mean and std
        if len(df) == 0:
            conc_mean, conc_std = np.nan, np.nan
        elif len(df) == 1:
            conc_mean = df[f'{unit} mean'].values[0]
            conc_std = df[f'{unit} std'].values[0]
        else:
            random_effects = random_effect(df, Tcol=f'{unit} mean', Wcol='Weight')
            conc_mean = random_effects['M']
            conc_std = random_effects['SE']
    
        
        # Add the mean and std to the dataframe
        final_data.append([metab, tissue, unit, np.round(conc_mean,2), np.round(conc_std,2)])
    
    # Filter on metabolites
    metabs_to_use = ['Asp', 'GABA', 'Gln', 'Glu', 'Lac', 'mI', 'NAA', 'NAAG', 'PE', 'Tau', 'sI', 'tCho', 'tCr']
    final_data = [row for row in final_data if row[0] in metabs_to_use]
    
    return pd.DataFrame(final_data, columns=['Metabolite', 'Tissue', 'Unit', 'Mean', 'Std'])

def create_t2_df(data_t2, tissues=['GM', 'WM']):
    unique_T = np.unique(data_t2['Tesla'])
    unique_metabs = np.unique(data_t2['Metabolite'])
    combinations = list(itertools.product(unique_metabs, unique_T, tissues))
    final_data = []
    for metab, tesla, tissue in combinations:
        df = data_t2[(data_t2['Metabolite'] == metab) & (data_t2['Tesla'] == tesla) & (data_t2['Tissue'] == tissue)]
        df = df[['Metabolite', 'Tesla', 'Tissue', 'Number subjects', 'T2 mean (ms)', 'T2 std (ms)']]
        df = df.dropna().reset_index(drop=True)
        
        # Calculate weight per sample
        df['Weight'] = 1 / df['T2 std (ms)']**2

        # Calculate the weighted mean and std
        if len(df) == 0:
            t2_mean, t2_std = np.nan, np.nan
        elif len(df) == 1:
            t2_mean = df['T2 mean (ms)'].values[0]
            t2_std = df['T2 std (ms)'].values[0]
        else:
            random_effects = random_effect(df, Tcol='T2 mean (ms)', Wcol='Weight')
            t2_mean = random_effects['M']
            t2_std = random_effects['SE']
    
        
        # Add the mean and std to the dataframe
        final_data.append([metab, tesla, tissue, np.round(t2_mean,2), np.round(t2_std,2)])
    
    # Filter on metabolites
    metabs_to_use = ['Asp', 'GABA', 'Gln', 'Glu', 'Lac', 'mI', 'NAA', 'NAAG', 'PE', 'Tau', 'sI', 'tCho', 'tCr']
    final_data = [row for row in final_data if row[0] in metabs_to_use]

    # Filter on field strength
    tesla_to_use = [3, 7]
    final_data = [row for row in final_data if row[1] in tesla_to_use]
    
    return pd.DataFrame(final_data, columns=['Metabolite', 'Tesla', 'Tissue', 'Mean', 'Std'])

if __name__ == '__main__':
    data_conc, data_t2 = load_data()
    df_concs = create_concs_df(data_conc)
    df_t2 = create_t2_df(data_t2)
    df_concs.to_csv('Concentrations.csv', index=False)
    df_t2.to_csv('T2.csv', index=False)
    