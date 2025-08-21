export type Property = {
  id: string;
  title: string;
  location?: string;
  type?: "apartment" | "villa" | "office" | "land";
  status?: "sale" | "rent";
  price?: number;
  images?: string[];
  description?: string;
};

export type LeadInput = {
  property_id: string;
  name: string;
  phone: string;
  note?: string;
  source?: string;
};