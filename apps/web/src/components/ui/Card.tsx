import * as React from 'react';

export default function Card({className='',children}:{className?:string;children:React.ReactNode}) {
  return (
    <div className={`rounded-xl border border-gray-200 p-4 shadow-sm ${className}`}>
      {children}
    </div>
  );
}