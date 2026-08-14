import { Routes } from '@angular/router';
import { CreateUser } from './Component/create-user/create-user';

export const routes: Routes = [
    {path:'create-user',component:CreateUser},
    {path:'',redirectTo: 'create-user',pathMatch :'full'}
];
